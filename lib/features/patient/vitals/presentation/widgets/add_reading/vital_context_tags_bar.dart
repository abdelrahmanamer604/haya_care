import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class VitalContextTagsBar extends StatelessWidget {
  final TextEditingController notesController;

  const VitalContextTagsBar({super.key, required this.notesController});

  void _toggleTag(String tag) {
    final current = notesController.text.trim();
    final parts = current.isEmpty
        ? <String>[]
        : current.split('·').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (parts.contains(tag)) {
      parts.remove(tag);
    } else {
      parts.add(tag);
    }
    notesController.text = parts.join(' · ');
    notesController.selection = TextSelection.collapsed(
      offset: notesController.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;
    final tags = [
      s.tagPoorSleep,
      s.tagSaltyMeal,
      s.tagStress,
      s.fastingTag,
      s.tagAfterMeds,
    ];

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: notesController,
      builder: (_, value, _) {
        final parts = value.text
            .split('·')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.contextTagsLabel,
              style: textTheme.labelMedium?.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: colors.brandNavy,
              ),
            ),
            SizedBox(height: 6.h),
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: tags.map((tag) {
                final selected = parts.contains(tag);
                return ChoiceChip(
                  label: Text(
                    tag,
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 11.sp,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                      color: selected ? AppColors.white : colors.brandNavy,
                    ),
                  ),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.orangeBadge,
                  backgroundColor: colors.inputBackground,
                  side: BorderSide(
                    color: selected ? AppColors.orangeBadge : colors.borderColor,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onSelected: (_) => _toggleTag(tag),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}
