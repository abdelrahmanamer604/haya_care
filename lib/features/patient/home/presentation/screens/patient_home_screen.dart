import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/routing/routes.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/sticky_pull_header_scroll_view.dart';
import 'package:haya_care/features/patient/home/presentation/cubit/patient_home_cubit.dart';
import 'package:haya_care/features/patient/home/presentation/cubit/patient_home_state.dart';
import 'package:haya_care/features/patient/home/presentation/widgets/home_header.dart';
import 'package:haya_care/features/patient/home/presentation/widgets/home_health_chart_card.dart';
import 'package:haya_care/features/patient/home/presentation/widgets/home_health_score_card.dart';
import 'package:haya_care/features/patient/home/presentation/widgets/home_sos_card.dart';
import 'package:haya_care/features/patient/home/presentation/widgets/home_vitals_section.dart';
import 'package:haya_care/features/patient/home/presentation/widgets/home_welcome_banner.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientHomeScreen extends StatefulWidget {
  final ValueChanged<VitalCategory?>? onOpenVitals;
  final VoidCallback? onOpenProfile;

  const PatientHomeScreen({super.key, this.onOpenVitals, this.onOpenProfile});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  final PatientHomeCubit _cubit = PatientHomeCubit();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit.loadHomeData(localeName: S.of(context)!.localeName);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PatientHomeCubit, PatientHomeState>(
      bloc: _cubit,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            bottom: false,
            child: AdaptiveScaffoldWrapper(
              maxContentWidth: 440,
              child: StickyPullHeaderScrollView(
                headerHeight: 54,
                header: HomeHeader(
                  userInitials: state.userInitials,
                  avatarPath: state.avatarPath,
                  unreadMessagesCount: state.unreadMessagesCount,
                  unreadNotificationsCount: state.unreadNotificationsCount,
                  onMessagesTap: () => Navigator.of(context).pushNamed(Routes.patientMessages),
                  onNotificationTap: () => Navigator.of(context).pushNamed(Routes.patientNotifications),
                  onProfileTap: widget.onOpenProfile,
                ),
                children: [
                  SizedBox(height: 12.h),
                  HomeWelcomeBanner(userName: state.userName),
                  SizedBox(height: 14.h),
                  const HomeSosCard(),
                  SizedBox(height: 14.h),
                  HomeHealthScoreCard(score: state.healthScore, streakDays: state.streakDays),
                  SizedBox(height: 20.h),
                  HomeVitalsSection(
                    latestByCategory: state.latestByCategory,
                    onCategoryTap: (c) => widget.onOpenVitals?.call(c),
                  ),
                  if (state.latestByCategory.isNotEmpty) ...[
                    SizedBox(height: 16.h),
                    HomeHealthChartCard(
                      selectedPeriod: state.selectedChartPeriod,
                      series: state.chartSeries,
                      onPeriodChanged: _cubit.selectChartPeriod,
                      onDetailsTap: () => Navigator.of(context).pushNamed(Routes.patientAnalytics),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
