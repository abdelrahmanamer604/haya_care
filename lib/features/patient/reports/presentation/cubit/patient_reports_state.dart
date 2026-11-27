sealed class PatientReportsState {
  const PatientReportsState();
}

class PatientReportsInitial extends PatientReportsState {
  const PatientReportsInitial();
}

class PatientReportsLoading extends PatientReportsState {
  const PatientReportsLoading();
}

class PatientReportsLoaded extends PatientReportsState {
  const PatientReportsLoaded();
}

class PatientReportsError extends PatientReportsState {
  final String message;
  const PatientReportsError(this.message);
}
