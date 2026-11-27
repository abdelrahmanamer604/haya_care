class PatientHealthTipsState {
  final int selectedFilter;

  const PatientHealthTipsState({this.selectedFilter = 0});

  PatientHealthTipsState copyWith({int? selectedFilter}) {
    return PatientHealthTipsState(
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }
}
