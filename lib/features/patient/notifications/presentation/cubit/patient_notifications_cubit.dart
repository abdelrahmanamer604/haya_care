import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/notifications/data/notifications_demo_data.dart';
import 'package:haya_care/features/patient/notifications/presentation/cubit/patient_notifications_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class PatientNotificationsCubit extends Cubit<PatientNotificationsState> {
  String _uid = 'guest';
  List<Map<String, dynamic>> _rawItems = [];
  S? _lastS;

  PatientNotificationsCubit() : super(const PatientNotificationsState()) {
    LocalPatientDataStore.revision.addListener(_onRevision);
    LocalAuthStore.revision.addListener(_onRevision);
  }

  void _onRevision() {
    if (_lastS != null && !isClosed) initIfNeeded(_lastS!);
  }

  Future<void> initIfNeeded(S s) async {
    _lastS = s;
    final user = await LocalAuthStore.getCurrentUser();
    _uid = user?.id ?? 'guest';
    _rawItems = await LocalPatientDataStore.loadPatientNotifications(_uid);
    if (isClosed) return;
    emit(PatientNotificationsState(
      items: _rawItems.map((m) => _toItem(m, s)).toList(),
    ));
  }

  NotificationItemData _toItem(Map<String, dynamic> m, S s) {
    final type = m['type'] as String? ?? 'requestAccepted';
    final name = m['doctorName'] as String? ?? '';
    final dt = DateTime.tryParse(m['timestampIso'] as String? ?? '');
    final time = dt != null
        ? DateFormat('h:mm a · d MMM', s.localeName).format(dt)
        : s.justNow;
    final isUnread = m['isUnread'] as bool? ?? false;
    return switch (type) {
      'newMessage' => NotificationItemData(
          title: '${s.patientNotifNewMsgTitle} · $name',
          body: (m['body'] as String? ?? '').trim().isNotEmpty ? (m['body'] as String).trim() : name,
          time: time, icon: Icons.chat_bubble_outline_rounded, isOrange: false, isUnread: isUnread,
        ),
      'newPrescription' => NotificationItemData(
          title: s.patientNotifPrescriptionTitle, body: s.patientNotifPrescriptionBody(name),
          time: time, icon: Icons.medication_outlined, isOrange: false, isUnread: isUnread,
        ),
      'thresholdsUpdated' => NotificationItemData(
          title: s.patientNotifThresholdTitle, body: s.patientNotifThresholdBody(name),
          time: time, icon: Icons.tune_rounded, isOrange: false, isUnread: isUnread,
        ),
      'abnormalReading' => NotificationItemData(
          title: s.patientNotifAbnormalTitle, body: m['body'] as String? ?? '',
          time: time, icon: Icons.monitor_heart_outlined, isOrange: true, isUnread: isUnread,
        ),
      'familyUrgentAlert' => NotificationItemData(
          title: s.patientNotifFamilyAlertTitle, body: s.patientNotifFamilyAlertBody(name),
          time: time, icon: Icons.emergency_outlined, isOrange: true, isUnread: isUnread,
        ),
      'sosSent' => NotificationItemData(
          title: s.sosTitle, body: s.sosSentSuccess,
          time: time, icon: Icons.emergency_outlined, isOrange: true, isUnread: isUnread,
        ),
      'familyInvite' => NotificationItemData(
          title: s.familyEmergencyTitle, body: name.isNotEmpty ? name : s.familyEmergencySubtitle,
          time: time, icon: Icons.group_add_outlined, isOrange: false, isUnread: isUnread,
        ),
      'requestDeclined' => NotificationItemData(
          title: s.patientNotifDeclinedTitle, body: s.patientNotifDeclinedBody(name),
          time: time, icon: Icons.info_outline_rounded, isOrange: true, isUnread: isUnread,
        ),
      _ => NotificationItemData(
          title: s.patientNotifAcceptedTitle, body: s.patientNotifAcceptedBody(name),
          time: time, icon: Icons.check_circle_outline_rounded, isOrange: false, isUnread: isUnread,
        ),
    };
  }

  void markRead(int index) {
    if (index < 0 || index >= _rawItems.length) return;
    if (_rawItems[index]['isUnread'] != true) return;
    _rawItems[index] = {..._rawItems[index], 'isUnread': false};
    LocalPatientDataStore.savePatientNotifications(_uid, _rawItems);
  }

  void markAllRead() {
    _rawItems = _rawItems.map((m) => {...m, 'isUnread': false}).toList();
    LocalPatientDataStore.savePatientNotifications(_uid, _rawItems);
  }

  void clearRead() {
    _rawItems = _rawItems.where((m) => m['isUnread'] == true).toList();
    LocalPatientDataStore.savePatientNotifications(_uid, _rawItems);
  }

  @override
  Future<void> close() {
    LocalPatientDataStore.revision.removeListener(_onRevision);
    LocalAuthStore.revision.removeListener(_onRevision);
    return super.close();
  }
}
