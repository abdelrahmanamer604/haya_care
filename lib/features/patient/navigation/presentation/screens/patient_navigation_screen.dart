import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/patient/ai_assistant/presentation/widgets/patient_ai_assistant_sheet.dart';
import 'package:haya_care/features/patient/doctors/presentation/screens/patient_doctors_screen.dart';
import 'package:haya_care/features/patient/home/presentation/screens/patient_home_screen.dart';
import 'package:haya_care/features/patient/navigation/presentation/widgets/patient_ai_fab.dart';
import 'package:haya_care/features/patient/navigation/presentation/widgets/patient_bottom_nav_bar.dart';
import 'package:haya_care/features/patient/profile/presentation/screens/patient_medications_screen.dart';
import 'package:haya_care/features/patient/profile/presentation/screens/patient_profile_screen.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/presentation/cubit/patient_vitals_cubit.dart';
import 'package:haya_care/features/patient/vitals/presentation/screens/patient_vitals_screen.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientNavigationScreen extends StatefulWidget {
  const PatientNavigationScreen({super.key});

  @override
  State<PatientNavigationScreen> createState() =>
      _PatientNavigationScreenState();
}

class _PatientNavigationScreenState extends State<PatientNavigationScreen> {
  int _currentIndex = 0;
  final PatientVitalsCubit _vitalsCubit = PatientVitalsCubit();
  final List<ScrollController> _tabControllers = List.generate(5, (_) => ScrollController());

  @override
  void dispose() {
    for (final c in _tabControllers) {
      c.dispose();
    }
    _vitalsCubit.close();
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() => _currentIndex = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = _tabControllers[index];
      if (ctrl.hasClients && ctrl.offset > 0) ctrl.jumpTo(0);
    });
  }

  void _openVitals(VitalCategory? category) {
    if (category != null) _vitalsCubit.selectCategory(category);
    _selectTab(1);
  }

  Future<void> _showExitConfirmationDialog() async {
    final s = S.of(context)!;
    final shouldExit = await AppFeedback.showConfirmDialog(
      context,
      title: s.exitAppTitle,
      message: s.exitAppMessage,
      confirmLabel: s.exitButton,
      cancelLabel: s.stayButton,
      confirmColor: AppColors.orangeBadge,
    );
    if (shouldExit) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      PatientHomeScreen(
        onOpenVitals: _openVitals,
        onOpenProfile: () => _selectTab(4),
      ),
      PatientVitalsScreen(cubit: _vitalsCubit),
      const PatientMedicationsScreen(),
      const PatientDoctorsScreen(),
      const PatientProfileScreen(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_currentIndex != 0) {
          _selectTab(0);
        } else {
          _showExitConfirmationDialog();
        }
      },
      child: Scaffold(
        extendBody: true,
        backgroundColor: context.theme.scaffoldBackgroundColor,
        body: IndexedStack(
          index: _currentIndex,
          children: List.generate(
            screens.length,
            (i) => PrimaryScrollController(
              controller: _tabControllers[i],
              child: TickerMode(enabled: _currentIndex == i, child: screens[i]),
            ),
          ),
        ),
        floatingActionButton: PatientAiFab(
          onTap: () => showPatientAiAssistantSheet(context),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar: PatientBottomNavBar(
          currentIndex: _currentIndex,
          onTap: _selectTab,
        ),
      ),
    );
  }
}
