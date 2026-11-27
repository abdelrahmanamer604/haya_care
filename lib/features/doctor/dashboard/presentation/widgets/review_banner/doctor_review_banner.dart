import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorReviewBanner extends StatelessWidget {
  final VoidCallback? onSimulateApproval;

  const DoctorReviewBanner({super.key, this.onSimulateApproval});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.warningAmber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warningAmber.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(color: AppColors.warningAmber.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10.r)),
            alignment: Alignment.center,
            child: Icon(Icons.hourglass_top_rounded, color: AppColors.warningAmber, size: 20.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(s.doctorUnderReviewTitle, style: context.textTheme.labelLarge?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: BoxDecoration(color: AppColors.warningAmber.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20.r)),
                      child: Text(s.pendingStatusBadge, style: context.textTheme.labelSmall?.copyWith(color: AppColors.warningAmber, fontWeight: FontWeight.bold, fontSize: 9.5.sp)),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(s.doctorUnderReviewSubtitle, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.5.sp)),
                if (onSimulateApproval != null) ...[
                  SizedBox(height: 8.h),
                  TextButton.icon(
                    onPressed: onSimulateApproval,
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    icon: Icon(Icons.verified_outlined, size: 15.sp, color: AppColors.orangeBadge),
                    label: Text(s.doctorSimulateApprovalBtn, style: context.textTheme.labelSmall?.copyWith(color: AppColors.orangeBadge, fontWeight: FontWeight.bold)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
