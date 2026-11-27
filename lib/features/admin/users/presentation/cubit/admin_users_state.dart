sealed class AdminUsersState {
  const AdminUsersState();
}

class AdminUsersInitial extends AdminUsersState {
  const AdminUsersInitial();
}

class AdminUsersLoading extends AdminUsersState {
  const AdminUsersLoading();
}

class AdminUsersLoaded extends AdminUsersState {
  const AdminUsersLoaded();
}

class AdminUsersError extends AdminUsersState {
  final String message;
  const AdminUsersError(this.message);
}
