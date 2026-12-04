import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/constants/app_assets.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:lottie/lottie.dart';

enum DoctorEmptyAnimationType { noTriage, noPatients, noSearchResults, noRequests, noMessages }

class DoctorEmptyStateAnimation extends StatelessWidget {
  final DoctorEmptyAnimationType type;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const DoctorEmptyStateAnimation({
    super.key,
    required this.type,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onActionTap,
  });

  String get _asset => switch (type) {
        DoctorEmptyAnimationType.noTriage => AppAssets.animAllStable,
        DoctorEmptyAnimationType.noPatients => AppAssets.animEmptyRequests,
        DoctorEmptyAnimationType.noSearchResults => AppAssets.animEmptySearch,
        DoctorEmptyAnimationType.noRequests => AppAssets.animEmptyRequests,
        DoctorEmptyAnimationType.noMessages => AppAssets.animEmptyChat,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: colors.borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(_asset, width: 118.r, height: 118.r, fit: BoxFit.contain),
          SizedBox(height: 10.h),
          Text(title, textAlign: TextAlign.center, style: context.textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          SizedBox(height: 4.h),
          Text(subtitle, textAlign: TextAlign.center, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.5.sp)),
          if (actionLabel != null && onActionTap != null) ...[
            SizedBox(height: 10.h),
            TextButton(
              onPressed: onActionTap,
              child: Text(actionLabel!, style: context.textTheme.labelMedium?.copyWith(color: AppColors.orangeBadge, fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }
}
