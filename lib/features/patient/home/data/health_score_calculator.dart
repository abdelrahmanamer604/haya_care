import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';

class HealthScoreResult {
  final int score;
  final int streakDays;

  const HealthScoreResult({required this.score, required this.streakDays});
}

class HealthScoreCalculator {
  HealthScoreCalculator._();

  static HealthScoreResult compute({
    required List<VitalReadingModel> readings,
    required List<Map<String, dynamic>> meds,
  }) {
    if (readings.isEmpty && meds.isEmpty) {
      return const HealthScoreResult(score: 0, streakDays: 0);
    }

    final uniqueDays = readings.map((r) => r.daysAgo).toSet();
    var streak = 0;
    var dayCursor = uniqueDays.contains(0) ? 0 : (uniqueDays.contains(1) ? 1 : -1);
    while (dayCursor != -1 && uniqueDays.contains(dayCursor)) {
      streak++;
      dayCursor++;
    }

    final recentDays = uniqueDays.where((d) => d <= 6).length;
    final loggingPts = ((recentDays / 7.0) * 55).round().clamp(0, 55);

    final int medsPts;
    if (meds.isEmpty) {
      medsPts = readings.isNotEmpty ? 20 : 0;
    } else {
      final taken = meds.where((m) => m['isTaken'] == true).length;
      medsPts = ((taken / meds.length) * 30).round().clamp(0, 30);
    }

    final int stabilityPts;
    if (readings.isEmpty) {
      stabilityPts = 10;
    } else {
      final sample = readings.take(10).toList();
      final good = sample
          .where((r) =>
              r.status == VitalStatus.normal || r.status == VitalStatus.stable)
          .length;
      stabilityPts = ((good / sample.length) * 15).round().clamp(0, 15);
    }

    final total = (loggingPts + medsPts + stabilityPts).clamp(0, 100);
    return HealthScoreResult(score: total, streakDays: streak);
  }
}
