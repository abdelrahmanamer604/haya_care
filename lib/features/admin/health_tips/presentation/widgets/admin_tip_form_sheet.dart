import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';
import 'package:haya_care/l10n/app_localizations.dart';

Future<void> showAdminTipFormSheet({
  required BuildContext context,
  HealthTipModel? existing,
  required Future<void> Function(
    int categoryId,
    String category,
    String title,
    String description,
  ) onSave,
}) async {
  final s = S.of(context)!;
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final descCtrl = TextEditingController(text: existing?.description ?? '');
  var selectedCat = existing?.categoryId ?? 1;
  final categories = {
    1: s.tipCategoryHeart,
    2: s.tipCategoryNutrition,
    3: s.tipCategoryMedications,
  };

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appColors.cardBackground,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final colors = ctx.appColors;
        final textTheme = ctx.textTheme;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20.w,
            18.h,
            20.w,
            MediaQuery.of(ctx).viewInsets.bottom + 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existing == null ? s.adminAddTipTitle : s.adminEditTipTitle,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.brandNavy,
                ),
              ),
              SizedBox(height: 12.h),
              DropdownButtonFormField<int>(
                initialValue: categories.containsKey(selectedCat) ? selectedCat : 1,
                decoration: InputDecoration(labelText: s.adminTipCategoryLabel),
                items: categories.entries
                    .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => selectedCat = v);
                },
              ),
              SizedBox(height: 10.h),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(labelText: s.adminTipTitleLabel),
              ),
              SizedBox(height: 10.h),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: InputDecoration(labelText: s.adminTipDescLabel),
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty ||
                      descCtrl.text.trim().isEmpty) {
                    return;
                  }
                  await onSave(
                    selectedCat,
                    categories[selectedCat] ?? s.tipCategoryHeart,
                    titleCtrl.text.trim(),
                    descCtrl.text.trim(),
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.white,
                ),
                child: Text(s.save),
              ),
            ],
          ),
        );
      },
    ),
  );
}
