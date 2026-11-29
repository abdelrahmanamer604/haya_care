import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_admin_store.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/features/admin/team/presentation/cubit/admin_team_state.dart';

class AdminTeamCubit extends Cubit<AdminTeamState> {
  AdminTeamCubit() : super(const AdminTeamState()) {
    LocalAuthStore.revision.addListener(_onRevision);
  }

  void _onRevision() {
    if (!isClosed) loadTeam();
  }

  Future<void> loadTeam() async {
    emit(state.copyWith(isLoading: true));
    final acting = await LocalAuthStore.getCurrentUser();
    final admins = await LocalAdminStore.getAdminUsers();
    if (isClosed) return;
    emit(state.copyWith(
      admins: admins,
      actingUser: acting,
      isLoading: false,
    ));
  }

  Future<AdminPromoteResult> promotePatientByEmail(String email) async {
    if (!(state.actingUser?.isSuperAdmin ?? false)) {
      return AdminPromoteResult.notFound;
    }
    return LocalAdminStore.promotePatientByEmail(email);
  }

  Future<bool> demoteAdmin(String targetUserId) async {
    final acting = state.actingUser;
    if (acting == null) return false;
    return LocalAdminStore.demoteAdmin(
      targetUserId: targetUserId,
      actingUser: acting,
    );
  }

  @override
  Future<void> close() {
    LocalAuthStore.revision.removeListener(_onRevision);
    return super.close();
  }
}
