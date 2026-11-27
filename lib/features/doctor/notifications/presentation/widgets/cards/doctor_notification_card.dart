import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/notifications/data/models/doctor_notification_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorNotificationCard extends StatelessWidget {
  final DoctorNotificationModel item;
  final VoidCallback onTap;

  const DoctorNotificationCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final (accent, badgeLabel) = switch (item.severity) {
      DoctorNotifSeverity.urgent => (AppColors.heartRateRed, s.doctorNotifBadgeUrgent),
      DoctorNotifSeverity.followUp => (AppColors.warningAmber, s.doctorNotifBadgeFollowUp),
      DoctorNotifSeverity.info => (AppColors.primaryBlue, s.doctorNotifBadgeInfo),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: item.isUnread ? accent.withValues(alpha: 0.4) : colors.borderColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12.r)),
              alignment: Alignment.center,
              child: Icon(item.icon, color: accent, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(item.title, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold))),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                        decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20.r)),
                        child: Text(badgeLabel, style: context.textTheme.labelSmall?.copyWith(color: accent, fontWeight: FontWeight.bold, fontSize: 9.5.sp)),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(item.body, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 12.sp)),
                  SizedBox(height: 6.h),
                  Text(item.timeAgo, style: context.textTheme.labelSmall?.copyWith(color: colors.secondaryText, fontSize: 10.sp)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
