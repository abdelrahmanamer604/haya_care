import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';

class AnalyticsMetricData {
  final VitalCategory category;
  final String avgValue;
  final String minValue;
  final String maxValue;
  final List<double> primaryPoints;
  final List<double>? secondaryPoints;
  final double minY;
  final double maxY;

  const AnalyticsMetricData({
    required this.category,
    required this.avgValue,
    required this.minValue,
    required this.maxValue,
    required this.primaryPoints,
    this.secondaryPoints,
    required this.minY,
    required this.maxY,
  });
}
