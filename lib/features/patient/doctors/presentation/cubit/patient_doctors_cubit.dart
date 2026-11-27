import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_care_models.dart';
import 'package:haya_care/core/local_store/local_ratings_store.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/patient_doctors_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientDoctorsCubit extends Cubit<PatientDoctorsState> {
  S? _lastS;
  final Map<String, LocalUser> _doctorUsers = {};

  PatientDoctorsCubit() : super(const PatientDoctorsState()) {
    LocalAuthStore.revision.addListener(_reloadIfReady);
    LocalCareBridge.revision.addListener(_reloadIfReady);
  }

  void _reloadIfReady() {
    if (_lastS != null) loadAvailableDoctors(_lastS!);
  }

  Future<void> loadAvailableDoctors(S s) async {
    _lastS = s;
    final docs = await LocalAuthStore.getAvailableDoctors();
    final currentPatient = await LocalAuthStore.getCurrentUser();
    final requests = await LocalCareBridge.getAllRequests();
    _doctorUsers
      ..clear()
      ..addEntries(docs.map((d) => MapEntry(d.id, d)));

    final reqMap = <String, CareRequestRecord>{};
    if (currentPatient != null) {
      for (final r in requests) {
        if (r.patientId == currentPatient.id) {
          reqMap[r.doctorId] = r;
        }
      }
    }

    final models = <DoctorModel>[];
    for (final u in docs) {
      final rating = await LocalRatingsStore.getDoctorAverageRating(u.id);
      models.add(DoctorModel(
        id: u.id,
        name: u.fullName,
        initials: u.initials,
        avatarPath: u.avatarPath,
        specialty: u.specialty.isEmpty ? s.familyMedicine : u.specialty,
        specialtyTitle: u.specialty.isEmpty ? s.familyMedicine : u.specialty,
        filter: DoctorSpecialtyFilter.all,
        yearsExperience: int.tryParse(u.experience) ?? 0,
        rating: rating,
        patientsCount: '0',
        availabilityStatus:
            u.isAvailable ? s.availableNowStatus : s.unavailableNowStatus,
        bio: u.bio.isNotEmpty ? u.bio : '—',
        slots: u.availabilitySlots
            .map((slot) => DoctorAvailabilitySlot(
                  day: slot['day'] ?? '',
                  time: slot['time'] ?? '',
                ))
            .where((slot) => slot.day.isNotEmpty || slot.time.isNotEmpty)
            .toList(),
      ));
    }

    if (isClosed) return;
    emit(state.copyWith(
      availableDoctors: models,
      requestsByDoctorId: reqMap,
    ));
  }

  void selectFilter(DoctorSpecialtyFilter filter) {
    if (state.selectedFilter == filter) return;
    emit(state.copyWith(selectedFilter: filter));
  }

  void setSearchQuery(String query) {
    final normalized = query.trim();
    if (state.searchQuery == normalized) return;
    emit(state.copyWith(searchQuery: normalized));
  }

  Future<void> sendCareRequest(
    DoctorModel doctor, {
    required bool shareHealthData,
  }) async {
    final patient = await LocalAuthStore.getCurrentUser();
    final docUser = _doctorUsers[doctor.id];
    if (patient == null || docUser == null) return;
    await LocalCareBridge.sendRequest(
      patient: patient,
      doctor: docUser,
      shareHealthData: shareHealthData,
    );
    await _reloadIfReadyAsync();
  }

  Future<void> cancelCareRequest(String doctorId) async {
    final patient = await LocalAuthStore.getCurrentUser();
    if (patient == null) return;
    await LocalCareBridge.cancelRequest(
      patientId: patient.id,
      doctorId: doctorId,
    );
    await _reloadIfReadyAsync();
  }

  Future<void> _reloadIfReadyAsync() async {
    if (_lastS != null) await loadAvailableDoctors(_lastS!);
  }

  List<DoctorModel> filterDoctors(List<DoctorModel> allDoctors) {
    final query = state.searchQuery.toLowerCase();
    return allDoctors.where((doctor) {
      final matchesFilter = state.selectedFilter == DoctorSpecialtyFilter.all ||
          doctor.filter == state.selectedFilter;
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return doctor.name.toLowerCase().contains(query) ||
          doctor.specialty.toLowerCase().contains(query) ||
          doctor.specialtyTitle.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Future<void> close() {
    LocalAuthStore.revision.removeListener(_reloadIfReady);
    LocalCareBridge.revision.removeListener(_reloadIfReady);
    return super.close();
  }
}
