import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class AdminDoctorApprovalCard extends StatelessWidget {
  final LocalUser doctor;
  final VoidCallback onTap;
  final VoidCallback onToggleApproval;

  const AdminDoctorApprovalCard({
    super.key,
    required this.doctor,
    required this.onTap,
    required this.onToggleApproval,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;
    final approved = doctor.isApproved;
    final badgeColor = approved ? AppColors.successGreen : AppColors.orangeBadge;
    final badgeBg = approved ? colors.greenSurface : colors.orangeSurface;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
        padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: colors.borderColor),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22.r,
            backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.14),
            child: Text(
              doctor.initials,
              style: textTheme.titleSmall?.copyWith(
                color: AppColors.primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctor.fullName,
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.brandNavy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  doctor.specialty.isNotEmpty ? doctor.specialty : doctor.email,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.secondaryText,
                    fontSize: 11.5.sp,
                  ),
                ),
                SizedBox(height: 6.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    approved ? s.adminApprovedBadge : s.doctorUnderReviewTitle,
                    style: textTheme.labelSmall?.copyWith(
                      color: badgeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 10.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          ElevatedButton(
            onPressed: onToggleApproval,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  approved ? colors.inputBackground : AppColors.primaryBlue,
              foregroundColor:
                  approved ? AppColors.heartRateRed : AppColors.white,
              elevation: 0,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              approved ? s.adminRevokeAction : s.adminApproveAction,
              style: textTheme.labelMedium?.copyWith(
                color: approved ? AppColors.heartRateRed : AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      ),
      ),
    );
  }
}
