import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/dashboard/data/models/doctor_dashboard_models.dart';
import 'package:haya_care/features/doctor/shared/presentation/widgets/doctor_empty_state_animation.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorRequestsSection extends StatelessWidget {
  final List<DoctorPatientRequestModel> requests;
  final ValueChanged<String> onAccept;
  final ValueChanged<String> onReject;

  const DoctorRequestsSection({
    super.key,
    required this.requests,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.doctorNewRequestsTitle, style: context.textTheme.titleMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
        Text(s.doctorNewRequestsSubtitle, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.sp)),
        SizedBox(height: 10.h),
        if (requests.isEmpty)
          DoctorEmptyStateAnimation(
            type: DoctorEmptyAnimationType.noRequests,
            title: s.doctorEmptyRequestsTitle,
            subtitle: s.doctorEmptyRequestsSub,
          )
        else
          ...requests.map((r) => _buildCard(context, s, r)),
      ],
    );
  }

  Widget _buildCard(BuildContext context, S s, DoctorPatientRequestModel r) {
    final colors = context.appColors;
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(color: colors.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(color: colors.navySurface, borderRadius: BorderRadius.circular(14.r)),
            alignment: Alignment.center,
            child: Text(r.initials, style: context.textTheme.labelLarge?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.name, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                Text(r.requestedAgo, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.sp)),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Icon(r.hasSharedData ? Icons.check_rounded : Icons.lock_outline_rounded, size: 12.sp, color: r.hasSharedData ? AppColors.successGreen : colors.secondaryText),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        r.hasSharedData ? s.doctorDataSharedApproved : s.doctorDataNotSharedYet,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(color: colors.secondaryText, fontSize: 10.sp),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          SizedBox(
            width: 74.w,
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 28.h,
                  child: ElevatedButton(
                    onPressed: () => onAccept(r.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.successGreen,
                      foregroundColor: AppColors.white,
                      minimumSize: Size.zero,
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                    ),
                    child: Text(s.doctorAcceptBtn, style: context.textTheme.labelSmall?.copyWith(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 10.sp)),
                  ),
                ),
                SizedBox(height: 5.h),
                SizedBox(
                  width: double.infinity,
                  height: 28.h,
                  child: OutlinedButton(
                    onPressed: () => onReject(r.id),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size.zero,
                      side: BorderSide(color: AppColors.heartRateRed.withValues(alpha: 0.4)),
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                    ),
                    child: Text(s.doctorRejectBtn, style: context.textTheme.labelSmall?.copyWith(color: AppColors.heartRateRed, fontWeight: FontWeight.bold, fontSize: 10.sp)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
