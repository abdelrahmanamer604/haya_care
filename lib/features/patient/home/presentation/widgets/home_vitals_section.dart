import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/widgets/empty_state_widget.dart';
import 'package:haya_care/features/patient/data/models/vital_item_model.dart';
import 'package:haya_care/features/patient/home/presentation/widgets/home_vital_card.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HomeVitalsSection extends StatelessWidget {
  final Map<VitalCategory, VitalReadingModel> latestByCategory;
  final ValueChanged<VitalCategory>? onCategoryTap;

  const HomeVitalsSection({
    super.key,
    required this.latestByCategory,
    this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final textTheme = context.textTheme;
    final colors = context.appColors;

    final vitals = latestByCategory.entries
        .map((e) => _toVitalItem(s, colors, e.key, e.value))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.healthSummaryTitle, style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 17.sp)),
        SizedBox(height: 2.h),
        Text(s.latestRecordedReadings, style: textTheme.labelSmall?.copyWith(fontSize: 11.sp)),
        SizedBox(height: 12.h),
        if (vitals.isEmpty)
          EmptyStateWidget(
            icon: Icons.monitor_heart_outlined,
            title: s.noReadingsTitle,
            subtitle: s.noReadingsSubtitle,
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 560 ? 3 : 2;
              return Column(
                children: [
                  for (var i = 0; i < vitals.length; i += cols) ...[
                    if (i > 0) SizedBox(height: 12.h),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var j = 0; j < cols; j++) ...[
                            if (j > 0) SizedBox(width: 12.w),
                            Expanded(
                              child: (i + j) < vitals.length
                                  ? HomeVitalCard(vital: vitals[i + j])
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
      ],
    );
  }

  VitalItemModel _toVitalItem(
    S s,
    dynamic colors,
    VitalCategory cat,
    VitalReadingModel reading,
  ) {
    final (label, unit, icon, color, bg) = switch (cat) {
      VitalCategory.bloodPressure => (s.bloodPressure, s.bloodPressureUnit, Icons.monitor_heart_outlined, AppColors.orangeBadge, colors.orangeSurface as Color),
      VitalCategory.bloodSugar => (s.bloodSugar, s.bloodSugarUnit, Icons.water_drop_outlined, colors.brandNavy as Color, colors.navySurface as Color),
      VitalCategory.weight => (s.weight, s.weightUnit, Icons.person_outline_rounded, AppColors.successGreen, colors.greenSurface as Color),
      VitalCategory.heartRate => (s.heartRate, s.heartRateUnit, Icons.favorite_border_rounded, AppColors.heartRateRed, colors.redSurface as Color),
      VitalCategory.oxygen => (s.oxygenLabel, s.oxygenUnit, Icons.air_rounded, AppColors.primaryBlue, colors.navySurface as Color),
      VitalCategory.temperature => (s.temperatureLabel, s.temperatureUnit, Icons.thermostat_rounded, AppColors.warningAmber, colors.orangeSurface as Color),
    };
    final ms = int.tryParse(reading.id);
    final localizedTime = ms != null
        ? DateFormat('h:mm a · d MMM', s.localeName)
            .format(DateTime.fromMillisecondsSinceEpoch(ms))
        : reading.timeLabel;
    return VitalItemModel(
      label: label,
      value: reading.value,
      unit: unit,
      timestamp: localizedTime,
      icon: icon,
      iconColor: color,
      iconBgColor: bg,
      status: reading.status,
      onTap: () => onCategoryTap?.call(cat),
    );
  }
}
