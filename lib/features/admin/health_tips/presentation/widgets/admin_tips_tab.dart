import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/features/admin/health_tips/presentation/cubit/admin_health_tips_cubit.dart';
import 'package:haya_care/features/admin/health_tips/presentation/cubit/admin_health_tips_state.dart';
import 'package:haya_care/features/admin/health_tips/presentation/widgets/admin_tip_card.dart';
import 'package:haya_care/features/admin/health_tips/presentation/widgets/admin_tip_form_sheet.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class AdminTipsTab extends StatelessWidget {
  final AdminHealthTipsCubit cubit;

  const AdminTipsTab({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return BlocBuilder<AdminHealthTipsCubit, AdminHealthTipsState>(
      bloc: cubit,
      builder: (context, state) {
        return Stack(
          children: [
            ListView.separated(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 84.h),
              itemCount: state.tips.length,
              separatorBuilder: (_, _) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final tip = state.tips[index];
                return AdminTipCard(
                  tip: tip,
                  onEdit: () => showAdminTipFormSheet(
                    context: context,
                    existing: tip,
                    onSave: (catId, cat, title, desc) async {
                      await cubit.saveTip(
                        s,
                        id: tip.id,
                        categoryId: catId,
                        category: cat,
                        title: title,
                        description: desc,
                      );
                      if (context.mounted) {
                        AppFeedback.showSuccess(context, s.adminTipSavedMsg);
                      }
                    },
                  ),
                  onDelete: () async {
                    await cubit.deleteTip(s, tip.id);
                    if (context.mounted) {
                      AppFeedback.showInfo(context, s.adminTipDeletedMsg);
                    }
                  },
                );
              },
            ),
            PositionedDirectional(
              end: 16.w,
              bottom: 16.h,
              child: FloatingActionButton(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                onPressed: () => showAdminTipFormSheet(
                  context: context,
                  onSave: (catId, cat, title, desc) async {
                    await cubit.saveTip(
                      s,
                      categoryId: catId,
                      category: cat,
                      title: title,
                      description: desc,
                    );
                    if (context.mounted) {
                      AppFeedback.showSuccess(context, s.adminTipSavedMsg);
                    }
                  },
                ),
                child: const Icon(Icons.add),
              ),
            ),
          ],
        );
      },
    );
  }
}
