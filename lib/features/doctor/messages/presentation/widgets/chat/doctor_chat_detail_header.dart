import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/local_store/last_seen_formatter.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorChatDetailHeader extends StatelessWidget {
  final String initials;
  final String name;
  final String lastSeenIso;
  final VoidCallback onClearChat;

  const DoctorChatDetailHeader({
    super.key,
    required this.initials,
    required this.name,
    required this.lastSeenIso,
    required this.onClearChat,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 8.h),
      child: Row(
        children: [
          IconButton(onPressed: () => Navigator.of(context).pop(), icon: Icon(context.backChevron, color: colors.brandNavy)),
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(color: colors.navySurface, borderRadius: BorderRadius.circular(12.r)),
            alignment: Alignment.center,
            child: Text(initials, style: context.textTheme.labelMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.textTheme.titleMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    if (isPeerOnline(lastSeenIso)) ...[
                      Container(width: 7.r, height: 7.r, decoration: const BoxDecoration(color: AppColors.successGreen, shape: BoxShape.circle)),
                      SizedBox(width: 5.w),
                    ],
                    Flexible(
                      child: Text(
                        formatLastSeen(lastSeenIso, s),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(color: colors.secondaryText, fontSize: 10.5.sp),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onClearChat,
            icon: Icon(Icons.delete_sweep_outlined, color: AppColors.heartRateRed, size: 18.sp),
            label: Text(s.clearChatAction, style: context.textTheme.labelSmall?.copyWith(color: AppColors.heartRateRed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
