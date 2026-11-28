import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/presentation/widgets/analytics/analytics_log_tile.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class AnalyticsReadingLog extends StatelessWidget {
  final List<VitalReadingModel> readings;
  final VoidCallback onViewAll;

  const AnalyticsReadingLog({
    super.key,
    required this.readings,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty) return const SizedBox.shrink();
    final s = S.of(context)!;
    final theme = context.theme;
    final textTheme = context.textTheme;
    final colors = context.appColors;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(s.readingsLogTitle, style: textTheme.labelMedium?.copyWith(fontSize: 17.sp, fontWeight: FontWeight.bold, color: colors.brandNavy)),
            GestureDetector(
              onTap: onViewAll,
              child: Text(s.viewAll, style: textTheme.titleSmall?.copyWith(fontSize: 12.sp, fontWeight: FontWeight.bold, color: AppColors.orangeBadge)),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        for (var i = 0; i < readings.length; i++) ...[
          if (i > 0) SizedBox(height: 10.h),
          AnalyticsLogTile(reading: readings[i], cardColor: theme.cardTheme.color),
        ],
      ],
    );
  }
}
