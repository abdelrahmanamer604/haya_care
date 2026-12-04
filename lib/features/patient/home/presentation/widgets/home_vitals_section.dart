import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/constants/app_assets.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/widgets/empty_state_widget.dart';
import 'package:haya_care/features/patient/home/data/home_vital_mapper.dart';
import 'package:haya_care/features/patient/home/presentation/widgets/home_vital_card.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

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
        .map((e) => mapReadingToVitalItem(
              s: s,
              colors: colors,
              category: e.key,
              reading: e.value,
              onTap: () => onCategoryTap?.call(e.key),
            ))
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
            lottieAsset: AppAssets.animEmptyVitals,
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
}
