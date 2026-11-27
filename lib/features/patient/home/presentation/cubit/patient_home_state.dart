import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';

sealed class PatientHomeState {
  final String userName;
  final String userInitials;
  final String avatarPath;
  final Map<VitalCategory, VitalReadingModel> latestByCategory;
  final int selectedChartPeriod;
  final Map<VitalCategory, List<double>> chartSeries;

  const PatientHomeState({
    this.userName = '',
    this.userInitials = '',
    this.avatarPath = '',
    this.latestByCategory = const {},
    this.selectedChartPeriod = 0,
    this.chartSeries = const {},
  });
}

class PatientHomeInitial extends PatientHomeState {
  const PatientHomeInitial({
    super.userName,
    super.userInitials,
    super.avatarPath,
    super.latestByCategory,
    super.selectedChartPeriod,
    super.chartSeries,
  });
}

class PatientHomeLoading extends PatientHomeState {
  const PatientHomeLoading({
    super.userName,
    super.userInitials,
    super.avatarPath,
    super.latestByCategory,
    super.selectedChartPeriod,
    super.chartSeries,
  });
}

class PatientHomeLoaded extends PatientHomeState {
  const PatientHomeLoaded({
    super.userName,
    super.userInitials,
    super.avatarPath,
    super.latestByCategory,
    super.selectedChartPeriod,
    super.chartSeries,
  });
}
