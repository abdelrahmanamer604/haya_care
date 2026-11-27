import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/theme/app_theme.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';

LineChartData buildHomeHealthChartData({
  required Map<VitalCategory, List<double>> series,
  required AppThemeColors colors,
  required TextTheme textTheme,
}) {
  final allVals = series.values.expand((e) => e).toList();
  final maxPoints = series.values.fold<int>(2, (m, v) => math.max(m, v.length));
  final minVal = allVals.isEmpty ? 0.0 : allVals.reduce(math.min);
  final maxVal = allVals.isEmpty ? 100.0 : allVals.reduce(math.max);
  final minY = math.max(0.0, minVal - 15);
  final maxY = maxVal + 15;

  return LineChartData(
    minX: 0,
    maxX: (maxPoints - 1).toDouble(),
    minY: minY,
    maxY: maxY == minY ? minY + 20 : maxY,
    gridData: FlGridData(
      show: true,
      drawVerticalLine: false,
      getDrawingHorizontalLine: (_) => FlLine(
        color: colors.borderColor.withValues(alpha: 0.7),
        strokeWidth: 1,
      ),
    ),
    titlesData: const FlTitlesData(show: false),
    borderData: FlBorderData(show: false),
    lineTouchData: LineTouchData(
      touchTooltipData: LineTouchTooltipData(
        getTooltipColor: (_) => colors.cardBackground,
        tooltipBorder: BorderSide(color: colors.borderColor),
        getTooltipItems: (spots) => spots
            .map((spot) => LineTooltipItem(
                  spot.y.toStringAsFixed(1),
                  textTheme.labelSmall!.copyWith(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: spot.bar.color ?? colors.primaryText,
                  ),
                ))
            .toList(),
      ),
    ),
    lineBarsData: [
      for (final entry in series.entries)
        _buildLineBar(
          values: entry.value,
          color: _colorFor(entry.key, colors),
          dashed: entry.key != VitalCategory.bloodPressure,
          dotStrokeColor: colors.cardBackground,
        ),
    ],
  );
}

Color _colorFor(VitalCategory cat, AppThemeColors colors) => switch (cat) {
      VitalCategory.bloodPressure => AppColors.orangeBadge,
      VitalCategory.bloodSugar => colors.brandNavy,
      VitalCategory.weight => AppColors.successGreen,
      VitalCategory.heartRate => AppColors.heartRateRed,
      VitalCategory.oxygen => AppColors.primaryBlue,
      VitalCategory.temperature => AppColors.warningAmber,
    };

LineChartBarData _buildLineBar({
  required List<double> values,
  required Color color,
  required bool dashed,
  required Color dotStrokeColor,
}) {
  return LineChartBarData(
    spots: List.generate(values.length, (i) => FlSpot(i.toDouble(), values[i])),
    isCurved: true,
    preventCurveOverShooting: true,
    color: color,
    barWidth: dashed ? 1.8 : 2.4,
    isStrokeCapRound: true,
    dashArray: dashed ? [5, 4] : null,
    dotData: FlDotData(
      show: !dashed,
      getDotPainter: (_, _, _, _) => FlDotCirclePainter(
        radius: 3.5,
        color: color,
        strokeWidth: 1.5,
        strokeColor: dotStrokeColor,
      ),
    ),
    belowBarData: BarAreaData(
      show: !dashed,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.14),
          color.withValues(alpha: 0.0),
        ],
      ),
    ),
  );
}
