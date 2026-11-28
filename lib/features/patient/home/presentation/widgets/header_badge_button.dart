import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';

class HeaderBadgeButton extends StatelessWidget {
  final IconData icon;
  final int badgeCount;
  final VoidCallback? onTap;

  const HeaderBadgeButton({
    super.key,
    required this.icon,
    required this.badgeCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = context.textTheme;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: context.theme.cardTheme.color,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 10, offset: Offset(0, 2))],
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: colors.primaryText, size: 19.sp),
          ),
          if (badgeCount > 0)
            PositionedDirectional(
              top: -4.h,
              end: -4.w,
              child: Container(
                width: 16.r,
                height: 16.r,
                decoration: const BoxDecoration(color: AppColors.orangeBadge, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  style: textTheme.labelSmall?.copyWith(fontSize: 9.sp, fontWeight: FontWeight.bold, color: AppColors.white, height: 1),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
