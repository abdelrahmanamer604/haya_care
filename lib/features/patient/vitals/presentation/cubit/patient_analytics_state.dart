import 'package:haya_care/features/patient/vitals/data/models/analytics_metric_data.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';

enum AnalyticsPeriod { daily, weekly, monthly }

class PatientAnalyticsState {
  final AnalyticsPeriod selectedPeriod;
  final List<AnalyticsMetricData> metrics;
  final List<VitalReadingModel> recentReadings;

  const PatientAnalyticsState({
    this.selectedPeriod = AnalyticsPeriod.weekly,
    this.metrics = const [],
    this.recentReadings = const [],
  });

  PatientAnalyticsState copyWith({
    AnalyticsPeriod? selectedPeriod,
    List<AnalyticsMetricData>? metrics,
    List<VitalReadingModel>? recentReadings,
  }) {
    return PatientAnalyticsState(
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      metrics: metrics ?? this.metrics,
      recentReadings: recentReadings ?? this.recentReadings,
    );
  }
}
