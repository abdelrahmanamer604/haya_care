import 'package:flutter/material.dart';
import 'package:haya_care/features/doctor/notifications/data/doctor_notifications_demo_data.dart';
import 'package:haya_care/features/doctor/notifications/data/models/doctor_notification_model.dart';
import 'package:haya_care/features/doctor/notifications/domain/repositories/doctor_notifications_repository.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorNotificationsRepositoryImpl implements DoctorNotificationsRepository {
  final List<DoctorNotificationModel> _items = [];
  bool _initialized = false;

  @override
  void initIfNeeded(S s) {
    if (_initialized) return;
    _items.addAll(getDoctorNotificationsDemo(s));
    _initialized = true;
  }

  @override
  List<DoctorNotificationModel> getNotifications() => List.unmodifiable(_items);

  @override
  int get unreadCount => _items.where((i) => i.isUnread).length;

  @override
  void pushReadingAlert(S s) {
    _items.insert(
      0,
      DoctorNotificationModel(
        id: 'dn_${DateTime.now().millisecondsSinceEpoch}',
        title: s.doctorNotifUrgentTitle,
        body: s.doctorNotifUrgentBody,
        timeAgo: s.doctorDemoPatient1Time,
        icon: Icons.monitor_heart_outlined,
        severity: DoctorNotifSeverity.urgent,
        isUnread: true,
      ),
    );
  }

  @override
  void markRead(int index) {
    if (index < 0 || index >= _items.length || !_items[index].isUnread) return;
    _items[index] = _items[index].copyWith(isUnread: false);
  }

  @override
  void markAllRead() {
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].isUnread) _items[i] = _items[i].copyWith(isUnread: false);
    }
  }

  @override
  void clearRead() => _items.removeWhere((item) => !item.isUnread);
}
