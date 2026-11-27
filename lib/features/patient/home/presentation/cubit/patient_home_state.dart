import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';

sealed class PatientHomeState {
  final String userName;
  final String userInitials;
  final Map<VitalCategory, VitalReadingModel> latestByCategory;

  const PatientHomeState({
    this.userName = '',
    this.userInitials = '',
    this.latestByCategory = const {},
  });
}

class PatientHomeInitial extends PatientHomeState {
  const PatientHomeInitial({
    super.userName,
    super.userInitials,
    super.latestByCategory,
  });
}

class PatientHomeLoading extends PatientHomeState {
  const PatientHomeLoading({
    super.userName,
    super.userInitials,
    super.latestByCategory,
  });
}

class PatientHomeLoaded extends PatientHomeState {
  const PatientHomeLoaded({
    super.userName,
    super.userInitials,
    super.latestByCategory,
  });
}
