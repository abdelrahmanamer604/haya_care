import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/admin/users/presentation/cubit/admin_users_state.dart';

class AdminUsersCubit extends Cubit<AdminUsersState> {
  AdminUsersCubit() : super(const AdminUsersInitial());

  Future<void> loadUsers() async {
    emit(const AdminUsersLoading());
    // TODO: Connect to AdminUsersRepository
    emit(const AdminUsersLoaded());
  }
}
