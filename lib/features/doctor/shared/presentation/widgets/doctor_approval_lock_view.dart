import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/constants/app_assets.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/widgets/review_banner/doctor_review_banner.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:lottie/lottie.dart';

class DoctorApprovalLockView extends StatelessWidget {
  const DoctorApprovalLockView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: AdaptiveScaffoldWrapper(
          maxContentWidth: 440,
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Lottie.asset(AppAssets.animUnderReview, width: 135.r, height: 135.r, fit: BoxFit.contain),
                SizedBox(height: 12.h),
                const DoctorReviewBanner(),
                SizedBox(height: 16.h),
                Text(
                  s.doctorLockedUntilApprovedMsg,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium?.copyWith(color: colors.secondaryText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
