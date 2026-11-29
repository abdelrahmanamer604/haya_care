import 'package:haya_care/core/local_store/local_user_model.dart';

class AdminApprovalsState {
  final List<LocalUser> doctors;
  final bool isLoading;

  const AdminApprovalsState({
    this.doctors = const [],
    this.isLoading = false,
  });

  AdminApprovalsState copyWith({
    List<LocalUser>? doctors,
    bool? isLoading,
  }) {
    return AdminApprovalsState(
      doctors: doctors ?? this.doctors,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
