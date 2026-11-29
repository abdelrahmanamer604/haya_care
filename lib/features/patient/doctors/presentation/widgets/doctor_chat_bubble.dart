import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/widgets/user_avatar_widget.dart';
import 'package:haya_care/features/patient/doctors/data/models/chat_message_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorChatBubble extends StatelessWidget {
  final ChatMessageModel message;
  final VoidCallback? onReply;
  final String senderInitials;
  final String senderAvatarPath;

  const DoctorChatBubble({
    super.key,
    required this.message,
    this.onReply,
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
    final textTheme = context.textTheme;
    final isPatient = message.isFromPatient;
    final metaColor = isPatient ? AppColors.splashSubtitleText : colors.secondaryText;

    final avatar = UserAvatarWidget(
      avatarPath: senderAvatarPath,
      initials: senderInitials,
      size: 28,
      backgroundColor: isPatient ? AppColors.splashBackground.withValues(alpha: 0.14) : colors.navySurface,
      textColor: colors.brandNavy,
    );

    final bubble = GestureDetector(
      onLongPress: () => _copy(context, s),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isPatient ? AppColors.splashBackground : colors.cardBackground,
          borderRadius: BorderRadiusDirectional.only(
            topStart: Radius.circular(18.r),
            topEnd: Radius.circular(18.r),
            bottomStart: Radius.circular(isPatient ? 18.r : 4.r),
            bottomEnd: Radius.circular(isPatient ? 4.r : 18.r),
          ),
          border: isPatient ? null : Border.all(color: colors.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.replyToText != null && message.replyToText!.isNotEmpty) ...[
              Container(
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 6.h),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: (isPatient ? AppColors.white : colors.brandNavy).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  message.replyToText!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(fontSize: 10.5.sp, color: metaColor),
                ),
              ),
            ],
            Text(
              message.text,
              style: textTheme.bodyMedium?.copyWith(fontSize: 13.5.sp, height: 1.45, color: isPatient ? AppColors.white : colors.primaryText),
            ),
            SizedBox(height: 6.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.dayLabel.isNotEmpty ? '${message.dayLabel} · ${message.time}' : message.time,
                  style: textTheme.labelSmall?.copyWith(fontSize: 10.sp, color: metaColor),
                ),
                if (isPatient) ...[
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
                      Icon(Icons.copy_rounded, size: 12.sp, color: metaColor),
                      SizedBox(width: 2.w),
                      Text(s.copyAction, style: textTheme.labelSmall?.copyWith(fontSize: 10.sp, color: metaColor)),
                    ],
                  ),
                ),
                if (onReply != null) ...[
                  SizedBox(width: 8.w),
                  InkWell(
                    onTap: onReply,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.reply_rounded, size: 13.sp, color: metaColor),
                        SizedBox(width: 2.w),
                        Text(s.doctorReplyAction, style: textTheme.labelSmall?.copyWith(fontSize: 10.sp, color: metaColor, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );

    return Row(
      mainAxisAlignment: isPatient ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: isPatient
          ? [Flexible(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: 250.w), child: bubble)), SizedBox(width: 6.w), avatar]
          : [avatar, SizedBox(width: 6.w), Flexible(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: 250.w), child: bubble))],
    );
  }
}
