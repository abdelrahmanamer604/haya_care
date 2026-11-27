import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';

class PatientMedicalReportsState {
  final int selectedPeriod;
  final bool isExporting;
  final ReportPeriodSummary? summary;

  const PatientMedicalReportsState({
    this.selectedPeriod = 0,
    this.isExporting = false,
    this.summary,
  });

  PatientMedicalReportsState copyWith({
    int? selectedPeriod,
    bool? isExporting,
    ReportPeriodSummary? summary,
  }) {
    return PatientMedicalReportsState(
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      isExporting: isExporting ?? this.isExporting,
      summary: summary ?? this.summary,
    );
  }
}
