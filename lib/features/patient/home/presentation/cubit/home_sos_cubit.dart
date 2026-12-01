import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_doctor_notifications_store.dart';
import 'package:haya_care/core/local_store/local_family_bridge.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/home/presentation/cubit/home_sos_state.dart';

class HomeSosCubit extends Cubit<HomeSosState> {
  Timer? _timer;

  HomeSosCubit() : super(const HomeSosState());

  Future<void> _notifyDoctorsSos() async {
    final user = await LocalAuthStore.getCurrentUser();
    if (user == null) return;
    final reqs = await LocalCareBridge.getAllRequests();
    final active = reqs.where((r) => r.patientId == user.id && r.status == 'accepted');
    final nowIso = DateTime.now().toIso8601String();
    for (final r in active) {
      await LocalDoctorNotificationsStore.add(r.doctorId, {
        'id': 'sos_${DateTime.now().microsecondsSinceEpoch}',
        'type': 'sosAlert',
        'patientName': user.fullName,
        'timestampIso': nowIso,
        'isUnread': true,
      });
    }
    final links = await LocalFamilyBridge.getAllLinks();
    for (final l in links.where((l) => l.patientId == user.id && l.status == 'accepted')) {
      await LocalPatientDataStore.addPatientNotification(l.memberId, {
        'id': 'sos_fam_${DateTime.now().microsecondsSinceEpoch}',
        'type': 'familyUrgentAlert',
        'doctorName': user.fullName,
        'timestampIso': nowIso,
        'isUnread': true,
      });
    }
    await LocalPatientDataStore.addPatientNotification(user.id, {
      'id': 'sos_self_${DateTime.now().microsecondsSinceEpoch}',
      'type': 'sosSent',
      'timestampIso': nowIso,
      'isUnread': true,
    });
  }

  void triggerSos() {
    if (state.isCoolingDown) return;
    _notifyDoctorsSos();
    emit(const HomeSosState(cooldownSeconds: 120));
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.cooldownSeconds <= 1) {
        timer.cancel();
        emit(const HomeSosState(cooldownSeconds: 0));
      } else {
        emit(HomeSosState(cooldownSeconds: state.cooldownSeconds - 1));
      }
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
