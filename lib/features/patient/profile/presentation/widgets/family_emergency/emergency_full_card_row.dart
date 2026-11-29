import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/utils/extensions.dart';

class EmergencyFullCardRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLtrValue;

  const EmergencyFullCardRow({
    super.key,
    required this.label,
    required this.value,
    this.isLtrValue = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = context.textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textTheme.bodySmall?.copyWith(fontSize: 12.sp, color: colors.secondaryText)),
          SizedBox(width: 12.w),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              textDirection: isLtrValue ? TextDirection.ltr : null,
              style: textTheme.labelMedium?.copyWith(fontSize: 12.5.sp, fontWeight: FontWeight.bold, color: colors.brandNavy),
            ),
          ),
        ],
      ),
    );
  }
}
