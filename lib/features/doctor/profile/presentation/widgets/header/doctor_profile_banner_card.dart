import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/profile/data/models/doctor_profile_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorProfileBannerCard extends StatelessWidget {
  final DoctorProfileModel profile;

  const DoctorProfileBannerCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final badgeColor = profile.isVerified ? AppColors.successGreen : AppColors.warningAmber;
    final badgeText = profile.isVerified ? s.doctorVerifiedBadge : s.pendingStatusBadge;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: colors.borderColor),
        boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          Container(
            width: 72.w,
            height: 72.w,
            decoration: BoxDecoration(
              color: colors.navySurface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: colors.borderColor),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.medical_services_outlined, color: colors.brandNavy, size: 34.sp),
          ),
          SizedBox(height: 12.h),
          Text(profile.name, style: context.textTheme.titleMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          SizedBox(height: 2.h),
          Text(profile.specialty, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
          SizedBox(height: 10.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
            decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20.r)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 6.w, height: 6.w, decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle)),
                SizedBox(width: 6.w),
                Text(badgeText, style: context.textTheme.labelSmall?.copyWith(color: badgeColor, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
