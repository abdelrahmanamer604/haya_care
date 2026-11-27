import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/features/doctor/patients/domain/repositories/doctor_patients_repository.dart';
import 'package:haya_care/features/doctor/patients/presentation/cubit/doctor_patients_state.dart';

class DoctorPatientsCubit extends Cubit<DoctorPatientsState> {
  final DoctorPatientsRepository _repository;
  final VoidCallback? onPatientsChanged;

  DoctorPatientFilter _filter = DoctorPatientFilter.all;
  String _query = '';

  DoctorPatientsCubit(this._repository, {this.onPatientsChanged})
      : super(const DoctorPatientsState());

  void refresh() {
    final all = _repository.getPatients();
    final q = _query.trim().toLowerCase();
    final filtered = all.where((p) {
      final matchesFilter = switch (_filter) {
        DoctorPatientFilter.all => true,
        DoctorPatientFilter.needsFollowUp => p.priority == DoctorPatientPriority.high || p.priority == DoctorPatientPriority.medium,
        DoctorPatientFilter.stable => p.priority == DoctorPatientPriority.normal,
      };
      return matchesFilter && (q.isEmpty || p.name.toLowerCase().contains(q));
    }).toList();
    emit(DoctorPatientsState(
      allPatients: all,
      filteredPatients: filtered,
      selectedFilter: _filter,
      searchQuery: _query,
    ));
  }

  void setFilter(DoctorPatientFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    refresh();
  }

  void setSearchQuery(String query) {
    _query = query;
    refresh();
  }

  void resetSearchAndFilter() {
    _query = '';
    _filter = DoctorPatientFilter.all;
    refresh();
  }

  void addPrescription(String patientId, DoctorPrescriptionItem item) {
    _repository.addPrescription(patientId, item);
    refresh();
  }

  void updateThresholds(String patientId, int bpMax, int sugarMax) {
    _repository.updateThresholds(patientId, bpMax, sugarMax);
    refresh();
  }

  void addPrivateNote(String patientId, String note) {
    _repository.addPrivateNote(patientId, note);
    refresh();
  }

  void endCareRelation(String patientId) {
    _repository.removePatient(patientId);
    refresh();
    onPatientsChanged?.call();
  }
}
