import 'package:flutter/material.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_doctor_notifications_store.dart';
import 'package:haya_care/features/doctor/notifications/data/models/doctor_notification_model.dart';
import 'package:haya_care/features/doctor/notifications/domain/repositories/doctor_notifications_repository.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class DoctorNotificationsRepositoryImpl implements DoctorNotificationsRepository {
  final List<DoctorNotificationModel> _items = [];
  List<Map<String, dynamic>> _raw = [];
  String _doctorId = '';
  bool _initialized = false;

  @override
  Future<void> initIfNeeded(S s) async {
    if (_initialized) return;
    _initialized = true;
    await refresh(s);
  }

  @override
  Future<void> refresh(S s) async {
    final user = await LocalAuthStore.getCurrentUser();
    _doctorId = user?.id ?? '';
    if (_doctorId.isEmpty) {
      _raw = [];
      _items.clear();
      return;
    }
    _raw = await LocalDoctorNotificationsStore.load(_doctorId);
    _items
      ..clear()
      ..addAll(_raw.map((m) => _mapItem(m, s)));
  }

  DoctorNotificationModel _mapItem(Map<String, dynamic> m, S s) {
    final type = m['type'] as String? ?? 'careRequest';
    final name = m['patientName'] as String? ?? '';
    final dt = DateTime.tryParse(m['timestampIso'] as String? ?? '');
    final timeAgo = dt != null
        ? DateFormat('h:mm a · d MMM', s.localeName).format(dt)
        : s.justNow;
    final isUnread = m['isUnread'] as bool? ?? false;
    final id = m['id'] as String? ?? '';

    switch (type) {
      case 'sosAlert':
        return DoctorNotificationModel(
          id: id,
          title: s.doctorNotifSosTitle,
          body: s.doctorNotifSosBody(name),
          timeAgo: timeAgo,
          icon: Icons.emergency_outlined,
          severity: DoctorNotifSeverity.urgent,
          isUnread: isUnread,
        );
      case 'criticalReading':
        return DoctorNotificationModel(
          id: id,
          title: '${s.doctorNotifUrgentTitle} · ${s.criticalStatus}',
          body: m['body'] as String? ?? name,
          timeAgo: timeAgo,
          icon: Icons.warning_amber_rounded,
          severity: DoctorNotifSeverity.urgent,
          isUnread: isUnread,
        );
      case 'followUpReading':
        return DoctorNotificationModel(
          id: id,
          title: '${s.doctorNotifUrgentTitle} · ${s.followUpStatus}',
          body: m['body'] as String? ?? name,
          timeAgo: timeAgo,
          icon: Icons.monitor_heart_outlined,
          severity: DoctorNotifSeverity.followUp,
          isUnread: isUnread,
        );
      case 'patientMessage':
        return DoctorNotificationModel(
          id: id,
          title: s.doctorNotifMsgTitle(name),
          body: m['body'] as String? ?? '',
          timeAgo: timeAgo,
          icon: Icons.chat_bubble_outline_rounded,
          severity: DoctorNotifSeverity.followUp,
          isUnread: isUnread,
        );
      default:
        return DoctorNotificationModel(
          id: id,
          title: s.doctorNotifCareReqTitle,
          body: s.doctorNotifCareReqBody(name),
          timeAgo: timeAgo,
          icon: Icons.person_add_alt_1_outlined,
          severity: DoctorNotifSeverity.info,
          isUnread: isUnread,
        );
    }
  }

  @override
  List<DoctorNotificationModel> getNotifications() => List.unmodifiable(_items);

  @override
  int get unreadCount => _items.where((i) => i.isUnread).length;

  @override
  Future<void> pushReadingAlert(S s) async {
    if (_doctorId.isEmpty) return;
    await LocalDoctorNotificationsStore.add(_doctorId, {
      'id': 'dn_${DateTime.now().microsecondsSinceEpoch}',
      'type': 'sosAlert',
      'patientName': s.doctorNotifUrgentTitle,
      'timestampIso': DateTime.now().toIso8601String(),
      'isUnread': true,
    });
  }

  @override
  Future<void> markRead(int index) async {
    if (index < 0 || index >= _items.length || !_items[index].isUnread) return;
    _items[index] = _items[index].copyWith(isUnread: false);
    if (index < _raw.length) _raw[index] = {..._raw[index], 'isUnread': false};
    if (_doctorId.isNotEmpty) {
      await LocalDoctorNotificationsStore.save(_doctorId, _raw);
    }
  }

  @override
  Future<void> markAllRead() async {
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].isUnread) _items[i] = _items[i].copyWith(isUnread: false);
    }
    _raw = _raw.map((m) => {...m, 'isUnread': false}).toList();
    if (_doctorId.isNotEmpty) {
      await LocalDoctorNotificationsStore.save(_doctorId, _raw);
    }
  }

  @override
  Future<void> clearRead() async {
    _items.removeWhere((item) => !item.isUnread);
    _raw = _raw.where((m) => m['isUnread'] == true).toList();
    if (_doctorId.isNotEmpty) {
      await LocalDoctorNotificationsStore.save(_doctorId, _raw);
    }
  }
}
