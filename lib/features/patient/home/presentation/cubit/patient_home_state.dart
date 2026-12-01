import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';

sealed class PatientHomeState {
  final String userName;
  final String userInitials;
  final String avatarPath;
  final Map<VitalCategory, VitalReadingModel> latestByCategory;
  final int selectedChartPeriod;
  final Map<VitalCategory, List<double>> chartSeries;
  final int unreadMessagesCount;
  final int unreadNotificationsCount;
  final int healthScore;
  final int streakDays;

  const PatientHomeState({
    this.userName = '',
    this.userInitials = '',
    this.avatarPath = '',
    this.latestByCategory = const {},
    this.selectedChartPeriod = 0,
    this.chartSeries = const {},
    this.unreadMessagesCount = 0,
    this.unreadNotificationsCount = 0,
    this.healthScore = 0,
    this.streakDays = 0,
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
    super.unreadMessagesCount,
    super.unreadNotificationsCount,
    super.healthScore,
    super.streakDays,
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
    super.unreadMessagesCount,
    super.unreadNotificationsCount,
    super.healthScore,
    super.streakDays,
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
    super.unreadMessagesCount,
    super.unreadNotificationsCount,
    super.healthScore,
    super.streakDays,
  });
}
