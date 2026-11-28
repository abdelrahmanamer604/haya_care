import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/widgets/user_avatar_widget.dart';
import 'package:haya_care/features/patient/home/presentation/widgets/header_badge_button.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class HomeHeader extends StatelessWidget {
  final String? userInitials;
  final String avatarPath;
  final int unreadMessagesCount;
  final int unreadNotificationsCount;
  final VoidCallback? onMessagesTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const HomeHeader({
    super.key,
    this.userInitials,
    this.avatarPath = '',
    this.unreadMessagesCount = 0,
    this.unreadNotificationsCount = 0,
    this.onMessagesTap,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colors = context.appColors;
    final s = S.of(context)!;

    return SizedBox(
      height: 40.r,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite_border_rounded, color: AppColors.orangeBadge, size: 20.sp),
              SizedBox(width: 6.w),
              RichText(
                text: TextSpan(
                  style: textTheme.headlineMedium?.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold, color: colors.primaryText),
                  children: [
                    const TextSpan(text: 'Haya'),
                    TextSpan(text: 'Care', style: textTheme.headlineMedium?.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.orangeBadge)),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HeaderBadgeButton(icon: Icons.mail_outline_rounded, badgeCount: unreadMessagesCount, onTap: onMessagesTap),
              SizedBox(width: 8.w),
              HeaderBadgeButton(icon: Icons.notifications_none_rounded, badgeCount: unreadNotificationsCount, onTap: onNotificationTap),
              SizedBox(width: 8.w),
              UserAvatarWidget(
                avatarPath: avatarPath,
                initials: (userInitials != null && userInitials!.isNotEmpty) ? userInitials! : s.defaultUserInitials,
                size: 38,
                backgroundColor: colors.orangeSurface,
                textColor: AppColors.orangeBadge,
                onTap: onProfileTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
