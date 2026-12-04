import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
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

  Future<void> addPrescription(String patientId, DoctorPrescriptionItem item) async {
    final doc = await LocalAuthStore.getCurrentUser();
    final docName = doc?.fullName.isNotEmpty == true ? doc!.fullName : item.prescribedBy;
    final resolved = DoctorPrescriptionItem(
      medication: item.medication,
      instructions: item.instructions,
      prescribedBy: docName,
      dateLabel: item.dateLabel,
    );
    _repository.addPrescription(patientId, resolved);
    final meds = await LocalPatientDataStore.loadMeds(patientId);
    meds.insert(0, {
      'id': 'rx_${DateTime.now().millisecondsSinceEpoch}',
      'name': resolved.medication,
      'dosage': docName,
      'schedule': resolved.instructions,
      'isTaken': false,
    });
    await LocalPatientDataStore.saveMeds(patientId, meds);
    await LocalPatientDataStore.addPatientNotification(patientId, {
      'id': 'notif_${DateTime.now().microsecondsSinceEpoch}',
      'doctorName': docName,
      'type': 'newPrescription',
      'timestampIso': DateTime.now().toIso8601String(),
      'isUnread': true,
    });
    if (!isClosed) refresh();
  }

  Future<void> updateThresholds(String patientId, int bpMax, int sugarMax) async {
    _repository.updateThresholds(patientId, bpMax, sugarMax);
    await LocalPatientDataStore.saveThresholds(patientId, bpMax, sugarMax);
    final doc = await LocalAuthStore.getCurrentUser();
    await LocalPatientDataStore.addPatientNotification(patientId, {
      'id': 'notif_${DateTime.now().microsecondsSinceEpoch}',
      'doctorName': doc?.fullName ?? '',
      'type': 'thresholdsUpdated',
      'timestampIso': DateTime.now().toIso8601String(),
      'isUnread': true,
    });
    if (!isClosed) refresh();
  }

  void addPrivateNote(String patientId, String note) {
    _repository.addPrivateNote(patientId, note);
    refresh();
  }

  Future<void> endCareRelation(String patientId) async {
    _repository.removePatient(patientId);
    final doc = await LocalAuthStore.getCurrentUser();
    if (doc != null) {
      await LocalCareBridge.cancelRequest(patientId: patientId, doctorId: doc.id);
    }
    if (!isClosed) {
      refresh();
      onPatientsChanged?.call();
    }
  }
}
