class PatientMessagesState {
  final String searchQuery;

  const PatientMessagesState({this.searchQuery = ''});

  PatientMessagesState copyWith({String? searchQuery}) {
    return PatientMessagesState(searchQuery: searchQuery ?? this.searchQuery);
  }
}
