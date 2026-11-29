import 'dart:math' as math;
import 'package:haya_care/core/utils/date_label_formatter.dart';
import 'package:haya_care/features/patient/vitals/data/models/analytics_metric_data.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/data/vital_status_evaluator.dart';
import 'package:haya_care/features/patient/vitals/presentation/cubit/patient_analytics_state.dart';

class VitalsAnalyticsCalculator {
  VitalsAnalyticsCalculator._();

  static List<VitalReadingModel> fromRawList(
    List<Map<String, dynamic>> raw, {
    String localeName = 'en',
    int bpMax = 135,
    int sugarMax = 140,
  }) {
    return raw.map((j) {
      final cat = VitalCategory.values.firstWhere(
        (c) => c.name == j['category'],
        orElse: () => VitalCategory.bloodPressure,
      );
      final id = j['id'] as String? ?? '';
      final val = j['value'] as String? ?? '';
      final ms = int.tryParse(id);
      final ts = DateTime.tryParse(j['timestampIso'] as String? ?? '') ??
          (ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null);
      final daysAgo = ts != null ? DateTime.now().difference(ts).inDays : (j['daysAgo'] as int? ?? 0);
      final localeLabel = formatReadingTimestamp(
        id: id,
        timestampIso: j['timestampIso'] as String?,
        fallback: j['timeLabel'] as String? ?? '',
        localeName: localeName,
      );
      return VitalReadingModel(
        id: id,
        category: cat,
        value: val,
        unit: j['unit'] as String? ?? '',
        timeLabel: localeLabel,
        note: j['note'] as String? ?? '',
        status: VitalStatusEvaluator.evaluate(category: cat, value: val, bpMax: bpMax, sugarMax: sugarMax),
        daysAgo: daysAgo,
      );
    }).toList();
  }

  static List<VitalReadingModel> filterByMaxDays(List<VitalReadingModel> all, int maxDays) =>
      all.where((r) => r.daysAgo <= maxDays).toList();

  static List<VitalReadingModel> filterByPeriod(
    List<VitalReadingModel> all,
    AnalyticsPeriod period,
  ) {
    final maxDays = switch (period) {
      AnalyticsPeriod.daily => 1,
      AnalyticsPeriod.weekly => 7,
      AnalyticsPeriod.monthly => 30,
    };
    return filterByMaxDays(all, maxDays);
  }

  static List<AnalyticsMetricData> buildMetricsForDays(
    List<VitalReadingModel> all,
    int maxDays,
  ) {
    final filtered = filterByMaxDays(all, maxDays);
    final result = <AnalyticsMetricData>[];
    for (final cat in VitalCategory.values) {
      final items = filtered.where((r) => r.category == cat).toList().reversed.toList();
      if (items.isEmpty) continue;
      if (cat == VitalCategory.bloodPressure) {
        final bp = _buildBpMetric(items);
        if (bp != null) result.add(bp);
      } else {
        final single = _buildSingleMetric(cat, items);
        if (single != null) result.add(single);
      }
    }
    return result;
  }

  static List<AnalyticsMetricData> buildMetrics(
    List<VitalReadingModel> all,
    AnalyticsPeriod period,
  ) {
    final maxDays = switch (period) {
      AnalyticsPeriod.daily => 1,
      AnalyticsPeriod.weekly => 7,
      AnalyticsPeriod.monthly => 30,
    };
    return buildMetricsForDays(all, maxDays);
  }

  static Map<VitalCategory, List<double>> buildHomeSeries(
    List<VitalReadingModel> all,
    int periodIndex,
  ) {
    final maxDays = switch (periodIndex) { 0 => 7, 1 => 30, _ => 90 };
    final metrics = buildMetricsForDays(all, maxDays);
    return {for (final m in metrics) m.category: m.primaryPoints};
  }

  static AnalyticsMetricData? _buildBpMetric(List<VitalReadingModel> items) {
    final sys = <double>[];
    final dia = <double>[];
    for (final r in items) {
      final parts = r.value.split('/');
      if (parts.length == 2) {
        final sVal = double.tryParse(parts[0].trim());
        final dVal = double.tryParse(parts[1].trim());
        if (sVal != null && dVal != null) {
          sys.add(sVal);
          dia.add(dVal);
        }
      }
    }
    if (sys.isEmpty) return null;
    final avgS = (sys.reduce((a, b) => a + b) / sys.length).round();
    final avgD = (dia.reduce((a, b) => a + b) / dia.length).round();
    final minS = sys.reduce(math.min);
    final maxS = sys.reduce(math.max);
    final minD = dia.reduce(math.min);
    final maxD = dia.reduce(math.max);
    return AnalyticsMetricData(
      category: VitalCategory.bloodPressure,
      avgValue: '$avgS/$avgD',
      minValue: '${minS.round()}/${minD.round()}',
      maxValue: '${maxS.round()}/${maxD.round()}',
      primaryPoints: sys.length == 1 ? [sys.first, sys.first] : sys,
      secondaryPoints: dia.length == 1 ? [dia.first, dia.first] : dia,
      minY: (minD - 10).clamp(30, 200),
      maxY: (maxS + 10).clamp(80, 260),
    );
  }

  static AnalyticsMetricData? _buildSingleMetric(
    VitalCategory cat,
    List<VitalReadingModel> items,
  ) {
    final vals = <double>[];
    for (final r in items) {
      final v = double.tryParse(r.value.trim());
      if (v != null) vals.add(v);
    }
    if (vals.isEmpty) return null;
    final isDecimal = cat == VitalCategory.weight || cat == VitalCategory.temperature;
    String fmt(double v) => isDecimal ? v.toStringAsFixed(1) : v.round().toString();
    final avg = vals.reduce((a, b) => a + b) / vals.length;
    final minV = vals.reduce(math.min);
    final maxV = vals.reduce(math.max);
    return AnalyticsMetricData(
      category: cat,
      avgValue: fmt(avg),
      minValue: fmt(minV),
      maxValue: fmt(maxV),
      primaryPoints: vals.length == 1 ? [vals.first, vals.first] : vals,
      minY: math.max(0, minV - (isDecimal ? 1.5 : 10)),
      maxY: maxV + (isDecimal ? 1.5 : 10),
    );
  }
}
