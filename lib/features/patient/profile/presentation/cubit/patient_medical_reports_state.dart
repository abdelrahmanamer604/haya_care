class PatientMedicalReportsState {
  final int selectedPeriod;
  final bool isExporting;

  const PatientMedicalReportsState({
    this.selectedPeriod = 1,
    this.isExporting = false,
  });

  PatientMedicalReportsState copyWith({
    int? selectedPeriod,
    bool? isExporting,
  }) {
    return PatientMedicalReportsState(
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      isExporting: isExporting ?? this.isExporting,
    );
  }
}
