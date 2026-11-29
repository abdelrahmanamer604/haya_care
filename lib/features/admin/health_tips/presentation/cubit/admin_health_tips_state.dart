import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';

class AdminHealthTipsState {
  final List<HealthTipModel> tips;
  final bool isLoading;

  const AdminHealthTipsState({
    this.tips = const [],
    this.isLoading = false,
  });

  AdminHealthTipsState copyWith({
    List<HealthTipModel>? tips,
    bool? isLoading,
  }) {
    return AdminHealthTipsState(
      tips: tips ?? this.tips,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
