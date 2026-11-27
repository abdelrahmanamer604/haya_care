import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/local_image_helper.dart';

class UserAvatarWidget extends StatelessWidget {
  final String avatarPath;
  final String initials;
  final double size;
  final VoidCallback? onTap;
  final bool showEditBadge;
  final Color? backgroundColor;
  final Color? textColor;

  const UserAvatarWidget({
    super.key,
    required this.avatarPath,
    required this.initials,
    this.size = 64,
    this.onTap,
    this.showEditBadge = false,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final provider = buildLocalImageProvider(avatarPath);
    final radius = size.r / 2;

    Widget avatar = CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? colors.navySurface,
      backgroundImage: provider,
      child: provider != null
          ? null
          : Text(
              initials,
              style: context.textTheme.titleMedium?.copyWith(
                fontSize: (size * 0.34).sp,
                fontWeight: FontWeight.bold,
                color: textColor ?? colors.brandNavy,
              ),
            ),
    );

    if (showEditBadge) {
      avatar = Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          PositionedDirectional(
            bottom: -2,
            end: -2,
            child: Container(
              width: 24.r,
              height: 24.r,
              decoration: BoxDecoration(
                color: AppColors.orangeBadge,
                shape: BoxShape.circle,
                border: Border.all(color: colors.cardBackground, width: 2),
              ),
              child: Icon(Icons.camera_alt_rounded, size: 13.sp, color: AppColors.white),
            ),
          ),
        ],
      );
    }

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }
}
