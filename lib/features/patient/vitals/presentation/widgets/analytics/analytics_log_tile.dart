import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/presentation/widgets/main/vital_reading_style.dart';

class AnalyticsLogTile extends StatelessWidget {
  final VitalReadingModel reading;
  final Color? cardColor;

  const AnalyticsLogTile({
    super.key,
    required this.reading,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 12, offset: Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(color: colors.orangeSurface, borderRadius: BorderRadius.circular(11.r)),
            alignment: Alignment.center,
            child: Icon(Icons.monitor_heart_outlined, color: AppColors.orangeBadge, size: 19.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(reading.value, style: textTheme.labelMedium?.copyWith(fontSize: 15.sp, fontWeight: FontWeight.bold, color: colors.brandNavy)),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(reading.timeLabel, maxLines: 2, softWrap: true, style: textTheme.labelSmall?.copyWith(fontSize: 11.sp, color: colors.secondaryText)),
                ),
              ],
            ),
          ),
          VitalStatusBadge(status: reading.status),
        ],
      ),
    );
  }
}
