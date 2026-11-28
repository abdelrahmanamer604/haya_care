import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/utils/extensions.dart';

class DoctorInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const DoctorInfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
        SizedBox(width: 12.w),
        Flexible(child: Text(value, textAlign: TextAlign.end, style: context.textTheme.bodySmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold))),
      ],
    );
  }
}
