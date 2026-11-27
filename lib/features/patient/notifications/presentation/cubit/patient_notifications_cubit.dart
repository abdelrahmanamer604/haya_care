import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/notifications/data/notifications_demo_data.dart';
import 'package:haya_care/features/patient/notifications/presentation/cubit/patient_notifications_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientNotificationsCubit extends Cubit<PatientNotificationsState> {
  bool _initialized = false;
  String _uid = 'guest';
  List<Map<String, dynamic>> _rawItems = [];

  PatientNotificationsCubit() : super(const PatientNotificationsState());

  Future<void> initIfNeeded(S s) async {
    if (_initialized) return;
    _initialized = true;
    final user = await LocalAuthStore.getCurrentUser();
    _uid = user?.id ?? 'guest';
    _rawItems = await LocalPatientDataStore.loadPatientNotifications(_uid);
    if (isClosed) return;
    emit(PatientNotificationsState(items: _rawItems.map((m) => _toItem(m, s)).toList()));
  }

  NotificationItemData _toItem(Map<String, dynamic> m, S s) {
    final type = m['type'] as String? ?? 'requestAccepted';
    final name = m['doctorName'] as String? ?? '';
    final isAccepted = type == 'requestAccepted';
    return NotificationItemData(
      title: isAccepted ? s.patientNotifAcceptedTitle : s.patientNotifDeclinedTitle,
      body: isAccepted ? s.patientNotifAcceptedBody(name) : s.patientNotifDeclinedBody(name),
      time: s.justNow,
      icon: isAccepted ? Icons.check_circle_outline_rounded : Icons.info_outline_rounded,
      isOrange: !isAccepted,
      isUnread: m['isUnread'] as bool? ?? false,
    );
  }

  void markAllRead() {
    _rawItems = _rawItems.map((m) => {...m, 'isUnread': false}).toList();
    LocalPatientDataStore.savePatientNotifications(_uid, _rawItems);
    final updated = state.items
        .map((item) => item.isUnread
            ? NotificationItemData(title: item.title, body: item.body, time: item.time, icon: item.icon, isOrange: item.isOrange, isUnread: false)
            : item)
        .toList();
    emit(PatientNotificationsState(items: updated));
  }

  void clearRead() {
    _rawItems = _rawItems.where((m) => m['isUnread'] == true).toList();
    LocalPatientDataStore.savePatientNotifications(_uid, _rawItems);
    emit(PatientNotificationsState(items: state.items.where((item) => item.isUnread).toList()));
  }
}
