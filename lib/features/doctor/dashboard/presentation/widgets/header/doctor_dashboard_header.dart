import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorDashboardHeader extends StatelessWidget {
  final String doctorName;
  final String specialty;
  final int unreadCount;
  final VoidCallback onNotificationsTap;

  const DoctorDashboardHeader({
    super.key,
    required this.doctorName,
    required this.specialty,
    required this.unreadCount,
    required this.onNotificationsTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final textTheme = context.textTheme;
    final topPad = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.fromSTEB(20.w, topPad + 16.h, 20.w, 42.h),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.splashBackground, AppColors.splashGradientEnd],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26.r)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border_rounded, color: AppColors.orangeBadge, size: 22.sp),
                  SizedBox(width: 6.w),
                  RichText(
                    text: TextSpan(
                      style: textTheme.headlineMedium?.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.white),
                      children: [
                        const TextSpan(text: 'Haya'),
                        TextSpan(text: 'Care', style: textTheme.headlineMedium?.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.orangeBadge)),
                      ],
                    ),
                  ),
                ],
              ),
              _buildNotifButton(context),
            ],
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Container(
                width: 54.w,
                height: 54.w,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.white.withValues(alpha: 0.25), width: 1.5),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.medical_services_outlined, color: AppColors.white, size: 26.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.doctorWelcomeBack, style: textTheme.labelSmall?.copyWith(color: AppColors.splashSubtitleText, fontSize: 11.sp)),
                    Text(doctorName, maxLines: 1, overflow: TextOverflow.ellipsis, style: textTheme.titleLarge?.copyWith(color: AppColors.white, fontWeight: FontWeight.bold)),
                    Text(specialty, maxLines: 1, overflow: TextOverflow.ellipsis, style: textTheme.bodySmall?.copyWith(color: AppColors.splashSubtitleText, fontSize: 11.5.sp)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotifButton(BuildContext context) {
    return GestureDetector(
      onTap: onNotificationsTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.white.withValues(alpha: 0.15)),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.notifications_none_rounded, color: AppColors.white, size: 20.sp),
          ),
          if (unreadCount > 0)
            PositionedDirectional(
              top: -4.h,
              end: -4.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                decoration: BoxDecoration(color: AppColors.orangeBadge, borderRadius: BorderRadius.circular(10.r), border: Border.all(color: AppColors.splashBackground, width: 1.5)),
                child: Text('$unreadCount', style: context.textTheme.labelSmall?.copyWith(color: AppColors.white, fontSize: 9.sp, fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }
}
