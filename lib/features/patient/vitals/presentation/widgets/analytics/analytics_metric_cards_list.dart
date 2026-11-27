import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/patient/vitals/data/models/analytics_metric_data.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/presentation/widgets/analytics/analytics_metric_card.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class AnalyticsMetricCardsList extends StatelessWidget {
  final List<AnalyticsMetricData> metrics;
  final List<String> xLabels;

  const AnalyticsMetricCardsList({
    super.key,
    required this.metrics,
    required this.xLabels,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;

    return Column(
      children: [
        for (var i = 0; i < metrics.length; i++) ...[
          if (i > 0) SizedBox(height: 16.h),
          _buildCard(s, colors, metrics[i]),
        ],
      ],
    );
  }

  Widget _buildCard(S s, dynamic colors, AnalyticsMetricData m) {
    final (title, subtitle, icon, color) = switch (m.category) {
      VitalCategory.bloodPressure => (s.bloodPressure, s.systolicAndDiastolic, Icons.monitor_heart_outlined, AppColors.orangeBadge),
      VitalCategory.bloodSugar => (s.bloodSugar, s.mgPerDlFull, Icons.water_drop_outlined, AppColors.orangeBadge),
      VitalCategory.weight => (s.weight, s.kilogramsFull, Icons.person_outline_rounded, AppColors.successGreen),
      VitalCategory.heartRate => (s.heartRate, s.beatsPerMinuteFull, Icons.favorite_border_rounded, AppColors.heartRateRed),
      VitalCategory.oxygen => (s.oxygenLabel, s.oxygenUnit, Icons.air_rounded, AppColors.primaryBlue),
      VitalCategory.temperature => (s.temperatureLabel, s.temperatureUnit, Icons.thermostat_rounded, AppColors.warningAmber),
    };
    return AnalyticsMetricCard(
      title: title,
      subtitle: subtitle,
      icon: icon,
      iconColor: color,
      avgValue: m.avgValue,
      minValue: m.minValue,
      maxValue: m.maxValue,
      primaryPoints: m.primaryPoints,
      primaryLineColor: color,
      secondaryPoints: m.secondaryPoints,
      secondaryLineColor: m.secondaryPoints != null ? colors.brandNavy as Color : null,
      minY: m.minY,
      maxY: m.maxY,
      xLabels: xLabels,
    );
  }
}
