import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorWorkHoursCard extends StatelessWidget {
  final List<Map<String, String>> slots;
  final VoidCallback onEditTap;

  const DoctorWorkHoursCard({
    super.key,
    required this.slots,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(color: colors.cardBackground, borderRadius: BorderRadius.circular(18.r), border: Border.all(color: colors.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(s.doctorWorkHoursTitle, style: context.textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
              InkWell(
                onTap: onEditTap,
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Icon(Icons.edit_outlined, size: 18.sp, color: colors.secondaryText),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          if (slots.isEmpty)
            Text(s.noAvailabilitySet, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText))
          else
            for (int i = 0; i < slots.length; i++) ...[
              if (i > 0) Divider(height: 18.h, color: colors.borderColor),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(slots[i]['day'] ?? '', style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
                  Text(slots[i]['time'] ?? '', style: context.textTheme.bodySmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
        ],
      ),
    );
  }
}
