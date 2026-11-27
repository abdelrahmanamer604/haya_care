enum AnalyticsPeriod { daily, weekly, monthly }

class PatientAnalyticsState {
  final AnalyticsPeriod selectedPeriod;
  const PatientAnalyticsState({this.selectedPeriod = AnalyticsPeriod.weekly});
}
