import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/admin/team/presentation/cubit/admin_team_cubit.dart';
import 'package:haya_care/features/admin/team/presentation/cubit/admin_team_state.dart';
import 'package:haya_care/features/admin/team/presentation/widgets/add_admin_sheet.dart';
import 'package:haya_care/features/admin/team/presentation/widgets/admin_member_card.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class AdminTeamTab extends StatelessWidget {
  final AdminTeamCubit cubit;

  const AdminTeamTab({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;
    return BlocBuilder<AdminTeamCubit, AdminTeamState>(
      bloc: cubit,
      builder: (context, state) {
        return Stack(
          children: [
            ListView.separated(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 84.h),
              itemCount: state.admins.length + (state.canManageTeam ? 0 : 1),
              separatorBuilder: (_, _) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                if (!state.canManageTeam && index == 0) {
                  return Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: colors.inputBackground,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Text(
                      s.adminReadOnlyTeamNote,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                  );
                }
                final itemIndex = state.canManageTeam ? index : index - 1;
                final member = state.admins[itemIndex];
                return AdminMemberCard(
                  member: member,
                  canRemove: state.canManageTeam,
                  onRemove: () async {
                    final removed = await cubit.demoteAdmin(member.id);
                    if (removed && context.mounted) {
                      AppFeedback.showInfo(context, s.adminRemovedSuccess);
                    }
                  },
                );
              },
            ),
            if (state.canManageTeam)
              PositionedDirectional(
                end: 16.w,
                bottom: 16.h,
                child: FloatingActionButton(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.white,
                  onPressed: () => showAddAdminSheet(
                    context: context,
                    onPromote: cubit.promotePatientByEmail,
                  ),
                  child: const Icon(Icons.person_add_alt_1_outlined),
                ),
              ),
          ],
        );
      },
    );
  }
}
