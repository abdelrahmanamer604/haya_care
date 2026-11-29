import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/features/admin/approvals/presentation/cubit/admin_approvals_cubit.dart';
import 'package:haya_care/features/admin/approvals/presentation/widgets/admin_approvals_tab.dart';
import 'package:haya_care/features/admin/health_tips/presentation/cubit/admin_health_tips_cubit.dart';
import 'package:haya_care/features/admin/health_tips/presentation/widgets/admin_tips_tab.dart';
import 'package:haya_care/features/admin/team/presentation/cubit/admin_team_cubit.dart';
import 'package:haya_care/features/admin/team/presentation/widgets/admin_team_tab.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final _approvalsCubit = AdminApprovalsCubit();
  final _tipsCubit = AdminHealthTipsCubit();
  final _teamCubit = AdminTeamCubit();
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      final s = S.of(context)!;
      _approvalsCubit.loadDoctors();
      _tipsCubit.loadTips(s);
      _teamCubit.loadTeam();
    }
  }

  @override
  void dispose() {
    _approvalsCubit.close();
    _tipsCubit.close();
    _teamCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: colors.cardBackground,
          elevation: 0,
          title: Text(
            s.adminPanelTitle,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.brandNavy,
            ),
          ),
          bottom: TabBar(
            labelColor: AppColors.primaryBlue,
            unselectedLabelColor: colors.secondaryText,
            indicatorColor: AppColors.primaryBlue,
            labelStyle: textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 12.sp,
            ),
            tabs: [
              Tab(text: s.adminDoctorsTab),
              Tab(text: s.adminTipsTab),
              Tab(text: s.adminTeamTab),
            ],
          ),
        ),
        body: AdaptiveScaffoldWrapper(
          maxContentWidth: 520,
          child: TabBarView(
            children: [
              AdminApprovalsTab(cubit: _approvalsCubit),
              AdminTipsTab(cubit: _tipsCubit),
              AdminTeamTab(cubit: _teamCubit),
            ],
          ),
        ),
      ),
    );
  }
}
