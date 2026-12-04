import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';

class DoctorPatientsState {
  final List<DoctorPatientModel> allPatients;
  final List<DoctorPatientModel> filteredPatients;
  final DoctorPatientFilter selectedFilter;
  final String searchQuery;

  const DoctorPatientsState({
    this.allPatients = const [],
    this.filteredPatients = const [],
    this.selectedFilter = DoctorPatientFilter.all,
    this.searchQuery = '',
  });

  DoctorPatientModel? findById(String id) {
    final idx = allPatients.indexWhere((p) => p.id == id);
    return idx == -1 ? null : allPatients[idx];
  }
}
