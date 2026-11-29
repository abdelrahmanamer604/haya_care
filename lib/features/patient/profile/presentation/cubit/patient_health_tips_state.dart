import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';

class PatientHealthTipsState {
  final int selectedFilter;
  final List<HealthTipModel> tips;
  final bool isLoading;

  const PatientHealthTipsState({
    this.selectedFilter = 0,
    this.tips = const [],
    this.isLoading = false,
  });

  PatientHealthTipsState copyWith({
    int? selectedFilter,
    List<HealthTipModel>? tips,
    bool? isLoading,
  }) {
    return PatientHealthTipsState(
      selectedFilter: selectedFilter ?? this.selectedFilter,
      tips: tips ?? this.tips,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
