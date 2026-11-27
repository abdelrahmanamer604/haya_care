import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_state.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/profile/presentation/cubit/doctor_profile_cubit.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/main/profile_preferences_toggles.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorPreferencesCard extends StatelessWidget {
  final DoctorProfileCubit cubit;
  final VoidCallback onSecurityTap;

  const DoctorPreferencesCard({super.key, required this.cubit, required this.onSecurityTap});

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
          Text(s.preferencesTitle, style: context.textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          SizedBox(height: 12.h),
          const ProfilePreferencesToggles(),
          Divider(height: 22.h, color: colors.borderColor),
          ValueListenableBuilder<bool>(
            valueListenable: AppState.largeTextMode,
            builder: (_, isLarge, _) => Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.largeTextModeTitle, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                      Text(s.largeTextModeSubtitle, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.sp)),
                    ],
                  ),
                ),
                Switch.adaptive(value: isLarge, activeThumbColor: AppColors.orangeBadge, onChanged: cubit.setLargeText),
              ],
            ),
          ),
          Divider(height: 18.h, color: colors.borderColor),
          InkWell(
            onTap: onSecurityTap,
            child: Row(
              children: [
                Icon(Icons.security_rounded, color: colors.brandNavy, size: 19.sp),
                SizedBox(width: 8.w),
                Expanded(child: Text(s.securitySessionsTitle, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold))),
                Icon(context.forwardChevron, color: colors.secondaryText, size: 18.sp),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
