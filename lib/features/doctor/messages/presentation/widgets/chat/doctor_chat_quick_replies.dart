import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorChatQuickReplies extends StatelessWidget {
  final ValueChanged<String> onReplyTap;

  const DoctorChatQuickReplies({super.key, required this.onReplyTap});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final replies = [s.doctorQuickReply1, s.doctorQuickReply2, s.doctorQuickReply3];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(s.doctorQuickRepliesLabel, style: context.textTheme.labelSmall?.copyWith(color: colors.secondaryText, fontWeight: FontWeight.bold)),
        ),
        SizedBox(height: 6.h),
        SizedBox(
          height: 36.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: replies.length,
            separatorBuilder: (_, _) => SizedBox(width: 8.w),
            itemBuilder: (_, i) => ActionChip(
              onPressed: () => onReplyTap(replies[i]),
              backgroundColor: colors.orangeSurface,
              side: BorderSide(color: AppColors.orangeBadge.withValues(alpha: 0.3)),
              label: Text(replies[i], style: context.textTheme.labelSmall?.copyWith(color: AppColors.orangeBadge, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ],
    );
  }
}
