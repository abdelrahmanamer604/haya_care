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
    if (type == 'newMessage') {
      final body = (m['body'] as String? ?? '').trim();
      return NotificationItemData(
        title: '${s.patientNotifNewMsgTitle} · $name',
        body: body.isNotEmpty ? body : name,
        time: time,
        icon: Icons.chat_bubble_outline_rounded,
        isOrange: false,
        isUnread: isUnread,
      );
    }
    final isAccepted = type == 'requestAccepted';
    return NotificationItemData(
      title: isAccepted ? s.patientNotifAcceptedTitle : s.patientNotifDeclinedTitle,
      body: isAccepted ? s.patientNotifAcceptedBody(name) : s.patientNotifDeclinedBody(name),
      time: time,
      icon: isAccepted ? Icons.check_circle_outline_rounded : Icons.info_outline_rounded,
      isOrange: !isAccepted,
      isUnread: isUnread,
    );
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
