import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/widgets/user_avatar_widget.dart';
import 'package:haya_care/features/doctor/messages/data/models/doctor_message_models.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorChatBubble extends StatelessWidget {
  final DoctorChatMessageModel message;
  final VoidCallback onReplyTap;
  final String senderInitials;
  final String senderAvatarPath;

  const DoctorChatBubble({
    super.key,
    required this.message,
    required this.onReplyTap,
    this.senderInitials = 'HC',
    this.senderAvatarPath = '',
  });

  void _copy(BuildContext context, S s) {
    Clipboard.setData(ClipboardData(text: message.text));
    AppFeedback.showSuccess(context, s.messageCopiedMsg);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final isDoc = message.isFromDoctor;
    final subColor = isDoc ? AppColors.splashSubtitleText : colors.secondaryText;

    final avatar = Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: UserAvatarWidget(
        avatarPath: senderAvatarPath,
        initials: senderInitials,
        size: 28,
        backgroundColor: isDoc ? AppColors.splashBackground.withValues(alpha: 0.14) : colors.navySurface,
        textColor: colors.brandNavy,
      ),
    );

    final bubble = GestureDetector(
      onLongPress: () => _copy(context, s),
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        constraints: BoxConstraints(maxWidth: 255.w),
        decoration: BoxDecoration(
          color: isDoc ? AppColors.splashBackground : colors.cardBackground,
          borderRadius: BorderRadius.circular(16.r),
          border: isDoc ? null : Border.all(color: colors.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.replyToText != null) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                margin: EdgeInsets.only(bottom: 6.h),
                decoration: BoxDecoration(
                  color: (isDoc ? AppColors.white : colors.brandNavy).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  message.replyToText!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(color: isDoc ? AppColors.white : colors.secondaryText, fontSize: 10.sp),
                ),
              ),
            ],
            Text(message.text, style: context.textTheme.bodySmall?.copyWith(color: isDoc ? AppColors.white : colors.primaryText)),
            SizedBox(height: 6.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${message.dayLabel} · ${message.timeLabel}', style: context.textTheme.labelSmall?.copyWith(color: subColor, fontSize: 9.5.sp)),
                if (isDoc) ...[
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.done_all_rounded,
                    size: 13.sp,
                    color: message.isSeen
                        ? AppColors.darkPrimaryText
                        : AppColors.white.withValues(alpha: 0.8),
                  ),
                ],
                SizedBox(width: 8.w),
                InkWell(
                  onTap: () => _copy(context, s),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.copy_rounded, size: 12.sp, color: subColor),
                      SizedBox(width: 2.w),
                      Text(s.copyAction, style: context.textTheme.labelSmall?.copyWith(color: subColor, fontSize: 9.5.sp)),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                InkWell(
                  onTap: onReplyTap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.reply_rounded, size: 13.sp, color: AppColors.orangeBadge),
                      SizedBox(width: 2.w),
                      Text(s.doctorReplyAction, style: context.textTheme.labelSmall?.copyWith(color: AppColors.orangeBadge, fontWeight: FontWeight.bold, fontSize: 9.5.sp)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return Row(
      mainAxisAlignment: isDoc ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: isDoc
          ? [Flexible(child: bubble), SizedBox(width: 6.w), avatar]
          : [avatar, SizedBox(width: 6.w), Flexible(child: bubble)],
    );
  }
}
