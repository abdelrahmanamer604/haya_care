sealed class PatientHomeState {
  final String userName;
  final String userInitials;

  const PatientHomeState({this.userName = '', this.userInitials = ''});
}

class PatientHomeInitial extends PatientHomeState {
  const PatientHomeInitial({super.userName, super.userInitials});
}

class PatientHomeLoading extends PatientHomeState {
  const PatientHomeLoading({super.userName, super.userInitials});
}

class PatientHomeLoaded extends PatientHomeState {
  const PatientHomeLoaded({super.userName, super.userInitials});
}
