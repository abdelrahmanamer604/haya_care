sealed class AdminApprovalsState {
  const AdminApprovalsState();
}

class AdminApprovalsInitial extends AdminApprovalsState {
  const AdminApprovalsInitial();
}

class AdminApprovalsLoading extends AdminApprovalsState {
  const AdminApprovalsLoading();
}

class AdminApprovalsLoaded extends AdminApprovalsState {
  const AdminApprovalsLoaded();
}

class AdminApprovalsError extends AdminApprovalsState {
  final String message;
  const AdminApprovalsError(this.message);
}
