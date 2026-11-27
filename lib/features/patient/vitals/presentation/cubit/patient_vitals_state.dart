import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';

class PatientVitalsState {
  final VitalCategory selectedCategory;
  final VitalDateFilter selectedFilter;
  final int version;

  const PatientVitalsState({
    this.selectedCategory = VitalCategory.bloodPressure,
    this.selectedFilter = VitalDateFilter.last7Days,
    this.version = 0,
  });
}
