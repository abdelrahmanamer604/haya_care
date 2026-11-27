import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/patient/doctors/data/models/chat_message_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorChatBubble extends StatelessWidget {
  final ChatMessageModel message;
  final VoidCallback? onReply;

  const DoctorChatBubble({super.key, required this.message, this.onReply});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;
    final isPatient = message.isFromPatient;
    final metaColor = isPatient ? AppColors.splashSubtitleText : colors.secondaryText;

    return Align(
      alignment: isPatient ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 265.w),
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
            boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 10, offset: Offset(0, 2))],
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
      ),
    );
  }
}
