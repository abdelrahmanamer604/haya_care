import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class AdminMemberCard extends StatelessWidget {
  final LocalUser member;
  final bool canRemove;
  final VoidCallback onRemove;

  const AdminMemberCard({
    super.key,
    required this.member,
    required this.canRemove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: colors.borderColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20.r,
            backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.14),
            child: Text(
              member.initials,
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
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        member.fullName,
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.brandNavy,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 7.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        member.isSuperAdmin
                            ? s.adminSuperBadge
                            : s.adminSubBadge,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 9.5.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  member.email,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.secondaryText,
                    fontSize: 11.5.sp,
                  ),
                ),
              ],
            ),
          ),
          if (canRemove && !member.isSuperAdmin)
            IconButton(
              onPressed: onRemove,
              icon: Icon(
                Icons.person_remove_outlined,
                color: AppColors.heartRateRed,
                size: 20.sp,
              ),
            ),
        ],
      ),
    );
  }
}
