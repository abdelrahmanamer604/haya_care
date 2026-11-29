import 'package:haya_care/core/local_store/local_user_model.dart';

class AdminTeamState {
  final List<LocalUser> admins;
  final LocalUser? actingUser;
  final bool isLoading;

  const AdminTeamState({
    this.admins = const [],
    this.actingUser,
    this.isLoading = false,
  });

  bool get canManageTeam => actingUser?.isSuperAdmin ?? false;

  AdminTeamState copyWith({
    List<LocalUser>? admins,
    LocalUser? actingUser,
    bool? isLoading,
  }) {
    return AdminTeamState(
      admins: admins ?? this.admins,
      actingUser: actingUser ?? this.actingUser,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
