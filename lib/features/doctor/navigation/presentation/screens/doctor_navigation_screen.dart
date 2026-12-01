import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/cubit/doctor_dashboard_cubit.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/cubit/doctor_dashboard_state.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/screens/doctor_dashboard_screen.dart';
import 'package:haya_care/features/doctor/messages/presentation/cubit/doctor_messages_cubit.dart';
import 'package:haya_care/features/doctor/messages/presentation/cubit/doctor_messages_state.dart';
import 'package:haya_care/features/doctor/messages/presentation/screens/doctor_messages_screen.dart';
import 'package:haya_care/features/doctor/navigation/presentation/widgets/doctor_bottom_nav_bar.dart';
import 'package:haya_care/features/doctor/notifications/data/repositories/doctor_notifications_repository_impl.dart';
import 'package:haya_care/features/doctor/notifications/presentation/cubit/doctor_notifications_cubit.dart';
import 'package:haya_care/features/doctor/notifications/presentation/screens/doctor_notifications_screen.dart';
import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/features/doctor/patients/data/repositories/doctor_patients_repository_impl.dart';
import 'package:haya_care/features/doctor/patients/presentation/cubit/doctor_patients_cubit.dart';
import 'package:haya_care/features/doctor/patients/presentation/screens/doctor_patients_screen.dart';
import 'package:haya_care/features/doctor/profile/presentation/cubit/doctor_profile_cubit.dart';
import 'package:haya_care/features/doctor/profile/presentation/screens/doctor_profile_screen.dart';
import 'package:haya_care/features/doctor/shared/data/repositories/doctor_care_requests_repository_impl.dart';
import 'package:haya_care/features/doctor/shared/presentation/widgets/doctor_approval_lock_view.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorNavigationScreen extends StatefulWidget {
  const DoctorNavigationScreen({super.key});

  @override
  State<DoctorNavigationScreen> createState() => _DoctorNavigationScreenState();
}

class _DoctorNavigationScreenState extends State<DoctorNavigationScreen> {
  final _requestsRepo = DoctorCareRequestsRepositoryImpl();
  final _patientsRepo = DoctorPatientsRepositoryImpl();
  final _notifsRepo = DoctorNotificationsRepositoryImpl();
  late final DoctorDashboardCubit _dashboardCubit;
  late final DoctorPatientsCubit _patientsCubit;
  late final DoctorNotificationsCubit _notifsCubit;
  late final DoctorMessagesCubit _messagesCubit;
  late final DoctorProfileCubit _profileCubit;
  final List<ScrollController> _tabControllers = List.generate(4, (_) => ScrollController());
  int _currentIndex = 0;

  void _selectTab(int index) {
    setState(() => _currentIndex = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = _tabControllers[index];
      if (ctrl.hasClients && ctrl.offset > 0) ctrl.jumpTo(0);
    });
  }

  @override
  void initState() {
    super.initState();
    _dashboardCubit = DoctorDashboardCubit(_requestsRepo, _patientsRepo, _notifsRepo, onPatientsChanged: () => _patientsCubit.refresh());
    _patientsCubit = DoctorPatientsCubit(_patientsRepo, onPatientsChanged: () => _dashboardCubit.refresh());
    _notifsCubit = DoctorNotificationsCubit(_notifsRepo, onChanged: () => _dashboardCubit.refresh());
    _messagesCubit = DoctorMessagesCubit();
    _profileCubit = DoctorProfileCubit(
      onAvailabilityChanged: (val) {
        _dashboardCubit.setAvailable(val);
        final s = S.of(context)!;
        AppFeedback.showInfo(context, val ? s.doctorAvailabilityOnMsg : s.doctorAvailabilityOffMsg);
      },
      onAlertsChanged: (val) {
        if (!val) return;
        final s = S.of(context)!;
        _notifsCubit.pushReadingAlert(s);
        AppFeedback.showSuccess(context, s.doctorNewReadingAlertPushed);
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = S.of(context)!;
    _dashboardCubit.initIfNeeded(s);
    _notifsCubit.initIfNeeded(s);
    _profileCubit.initIfNeeded(s);
    _messagesCubit.syncLocalThreads(s);
  }

  @override
  void dispose() {
    for (final c in _tabControllers) { c.dispose(); }
    _dashboardCubit.close(); _patientsCubit.close(); _notifsCubit.close();
    _messagesCubit.close(); _profileCubit.close();
    super.dispose();
  }

  Future<void> _showExitDialog() async {
    final s = S.of(context)!;
    final exit = await AppFeedback.showConfirmDialog(context, title: s.exitAppTitle, message: s.exitAppMessage, confirmLabel: s.exitButton, cancelLabel: s.stayButton, confirmColor: AppColors.orangeBadge);
    if (exit) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DoctorDashboardScreen(
        cubit: _dashboardCubit,
        patientsCubit: _patientsCubit,
        onViewAllPatients: () { _patientsCubit.setFilter(DoctorPatientFilter.needsFollowUp); _selectTab(1); },
        onOpenNotifications: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorNotificationsScreen(cubit: _notifsCubit))),
      ),
      DoctorPatientsScreen(cubit: _patientsCubit),
      DoctorMessagesScreen(cubit: _messagesCubit),
      DoctorProfileScreen(cubit: _profileCubit),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_currentIndex != 0) { _selectTab(0); return; }
        _showExitDialog();
      },
      child: Scaffold(
        extendBody: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: BlocBuilder<DoctorDashboardCubit, DoctorDashboardState>(
          bloc: _dashboardCubit,
          builder: (_, dashState) {
            final tabScreens = [
              screens[0],
              dashState.isUnderReview ? const DoctorApprovalLockView() : screens[1],
              dashState.isUnderReview ? const DoctorApprovalLockView() : screens[2],
              screens[3],
            ];
            return IndexedStack(
              index: _currentIndex,
              children: List.generate(tabScreens.length, (i) => PrimaryScrollController(controller: _tabControllers[i], child: TickerMode(enabled: _currentIndex == i, child: tabScreens[i]))),
            );
          },
        ),
        bottomNavigationBar: BlocBuilder<DoctorMessagesCubit, DoctorMessagesState>(
          bloc: _messagesCubit,
          builder: (_, msgState) => DoctorBottomNavBar(currentIndex: _currentIndex, unreadMessages: msgState.totalUnread, onTap: _selectTab),
        ),
      ),
    );
  }
}
