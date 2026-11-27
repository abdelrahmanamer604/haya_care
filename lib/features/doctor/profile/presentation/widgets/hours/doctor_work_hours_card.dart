import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorWorkHoursCard extends StatelessWidget {
  const DoctorWorkHoursCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(color: colors.cardBackground, borderRadius: BorderRadius.circular(18.r), border: Border.all(color: colors.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.doctorWorkHoursTitle, style: context.textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(s.doctorWorkDaysSunTue, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
              Text(s.doctorWorkHoursSunTueVal, style: context.textTheme.bodySmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
            ],
          ),
          Divider(height: 18.h, color: colors.borderColor),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(s.doctorWorkDayThu, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
              Text(s.doctorWorkHoursThuVal, style: context.textTheme.bodySmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
