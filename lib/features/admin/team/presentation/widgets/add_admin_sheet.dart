import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/local_store/local_admin_store.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/l10n/app_localizations.dart';

Future<void> showAddAdminSheet({
  required BuildContext context,
  required Future<AdminPromoteResult> Function(String email) onPromote,
}) async {
  final s = S.of(context)!;
  final emailCtrl = TextEditingController();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appColors.cardBackground,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
    ),
    builder: (ctx) {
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
              s.adminAddMemberTitle,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.brandNavy,
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: s.email,
                hintText: s.adminEmailHint,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () async {
                final email = emailCtrl.text.trim();
                if (email.isEmpty) return;
                final result = await onPromote(email);
                if (!ctx.mounted) return;
                switch (result) {
                  case AdminPromoteResult.success:
                    Navigator.of(ctx).pop();
                    AppFeedback.showSuccess(context, s.adminPromotedSuccess);
                  case AdminPromoteResult.notFound:
                    AppFeedback.showError(ctx, s.adminNotFoundError);
                  case AdminPromoteResult.isDoctor:
                    AppFeedback.showError(ctx, s.adminDoctorCannotPromoteError);
                  case AdminPromoteResult.alreadyAdmin:
                    AppFeedback.showInfo(ctx, s.adminAlreadyAdminError);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
              ),
              child: Text(s.adminAddButton),
            ),
          ],
        ),
      );
    },
  );
}
