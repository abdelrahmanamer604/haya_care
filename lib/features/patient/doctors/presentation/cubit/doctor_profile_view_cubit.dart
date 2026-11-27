import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_ratings_store.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/doctor_profile_view_state.dart';

class DoctorProfileViewCubit extends Cubit<DoctorProfileViewState> {
  DoctorModel? _doctor;
  LocalUser? _patient;

  DoctorProfileViewCubit() : super(const DoctorProfileViewState()) {
    LocalCareBridge.revision.addListener(_reload);
  }

  void _reload() {
    if (_doctor != null) load(_doctor!);
  }

  Future<void> load(DoctorModel doctor) async {
    _doctor = doctor;
    _patient = await LocalAuthStore.getCurrentUser();
    final avg = await LocalRatingsStore.getDoctorAverageRating(doctor.id);
    var status = DoctorCareStatus.none;
    var share = false;
    if (_patient != null) {
      final reqs = await LocalCareBridge.getAllRequests();
      final match = reqs.where((r) => r.patientId == _patient!.id && r.doctorId == doctor.id).firstOrNull;
      if (match != null) {
        share = match.shareHealthData;
        status = switch (match.status) { 'accepted' => DoctorCareStatus.active, 'pending' => DoctorCareStatus.pending, _ => DoctorCareStatus.none };
      }
    }
    if (!isClosed) emit(DoctorProfileViewState(status: status, shareData: share, rating: avg));
  }

  Future<void> toggleShare(bool value) async {
    emit(state.copyWith(shareData: value));
    final p = _patient ?? await LocalAuthStore.getCurrentUser();
    if (p != null && _doctor != null && state.status != DoctorCareStatus.none) {
      await LocalCareBridge.updateShareHealthData(patientId: p.id, doctorId: _doctor!.id, shareHealthData: value);
    }
  }

  Future<void> sendRequest(DoctorModel doctor) async {
    final p = _patient ?? await LocalAuthStore.getCurrentUser();
    if (p == null) return;
    final docs = await LocalAuthStore.getAvailableDoctors();
    final docUser = docs.where((d) => d.id == doctor.id).firstOrNull;
    if (docUser == null) return;
    await LocalCareBridge.sendRequest(patient: p, doctor: docUser, shareHealthData: state.shareData);
    if (!isClosed) emit(state.copyWith(status: DoctorCareStatus.pending));
  }

  Future<void> cancelRequest(String doctorId) async {
    final p = _patient ?? await LocalAuthStore.getCurrentUser();
    if (p == null) return;
    await LocalCareBridge.cancelRequest(patientId: p.id, doctorId: doctorId);
    if (!isClosed) emit(state.copyWith(status: DoctorCareStatus.none));
  }

  Future<void> rateDoctor(String doctorId, int stars) async {
    final p = _patient ?? await LocalAuthStore.getCurrentUser();
    await LocalRatingsStore.saveDoctorRating(doctorId, p?.id ?? 'guest', stars);
    final avg = await LocalRatingsStore.getDoctorAverageRating(doctorId);
    if (!isClosed) emit(state.copyWith(rating: avg));
  }

  @override
  Future<void> close() {
    LocalCareBridge.revision.removeListener(_reload);
    return super.close();
  }
}
