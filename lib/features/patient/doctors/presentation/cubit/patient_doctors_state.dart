import 'package:haya_care/core/local_store/local_care_models.dart';
import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';

class PatientDoctorsState {
  final DoctorSpecialtyFilter selectedFilter;
  final String searchQuery;
  final List<DoctorModel> availableDoctors;
  final Map<String, CareRequestRecord> requestsByDoctorId;

  const PatientDoctorsState({
    this.selectedFilter = DoctorSpecialtyFilter.all,
    this.searchQuery = '',
    this.availableDoctors = const [],
    this.requestsByDoctorId = const {},
  });

  PatientDoctorsState copyWith({
    DoctorSpecialtyFilter? selectedFilter,
    String? searchQuery,
    List<DoctorModel>? availableDoctors,
    Map<String, CareRequestRecord>? requestsByDoctorId,
  }) {
    return PatientDoctorsState(
      selectedFilter: selectedFilter ?? this.selectedFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      availableDoctors: availableDoctors ?? this.availableDoctors,
      requestsByDoctorId: requestsByDoctorId ?? this.requestsByDoctorId,
    );
  }
}
