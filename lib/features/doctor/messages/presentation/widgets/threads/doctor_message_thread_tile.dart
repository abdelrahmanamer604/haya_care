import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/messages/data/models/doctor_message_models.dart';

class DoctorMessageThreadTile extends StatelessWidget {
  final DoctorMessageThreadModel thread;
  final VoidCallback onTap;

  const DoctorMessageThreadTile({super.key, required this.thread, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 4.w),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.borderColor))),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(color: colors.navySurface, borderRadius: BorderRadius.circular(14.r)),
              alignment: Alignment.center,
              child: Text(thread.initials, style: context.textTheme.labelLarge?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(thread.patientName, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                  SizedBox(height: 2.h),
                  Text(thread.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.5.sp)),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(thread.timeAgo, style: context.textTheme.labelSmall?.copyWith(color: colors.secondaryText, fontSize: 10.sp)),
                if (thread.unreadCount > 0) ...[
                  SizedBox(height: 5.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                    decoration: BoxDecoration(color: AppColors.orangeBadge, borderRadius: BorderRadius.circular(20.r)),
                    child: Text('${thread.unreadCount}', style: context.textTheme.labelSmall?.copyWith(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 10.sp)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
