import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/constants/app_assets.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/app_segmented_toggle.dart';
import 'package:haya_care/core/widgets/empty_state_widget.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_health_tips_cubit.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_health_tips_state.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/health_tips/health_tip_card.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/shared/profile_sub_header.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientHealthTipsScreen extends StatefulWidget {
  const PatientHealthTipsScreen({super.key});

  @override
  State<PatientHealthTipsScreen> createState() =>
      _PatientHealthTipsScreenState();
}

class _PatientHealthTipsScreenState extends State<PatientHealthTipsScreen> {
  final PatientHealthTipsCubit _cubit = PatientHealthTipsCubit();
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      _cubit.loadTips(S.of(context)!);
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: AdaptiveScaffoldWrapper(
          maxContentWidth: 440,
          child: BlocBuilder<PatientHealthTipsCubit, PatientHealthTipsState>(
            bloc: _cubit,
            builder: (context, state) {
              final tips = _cubit.filterTips(state.tips);
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileSubHeader(title: s.healthTipsTitle, subtitle: s.healthTipsPageSubtitle),
                    SizedBox(height: 18.h),
                    AppSegmentedToggle<int>(
                      height: 42.h,
                      borderRadius: 14.0,
                      fontSize: 11.5,
                      selectedValue: state.selectedFilter,
                      onChanged: _cubit.selectFilter,
                      options: [
                        AppToggleOption(value: 0, label: s.tipCategoryAll),
                        AppToggleOption(value: 1, label: s.tipCategoryHeart),
                        AppToggleOption(value: 2, label: s.tipCategoryNutrition),
                        AppToggleOption(value: 3, label: s.tipCategoryMedications),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    if (tips.isEmpty)
                      EmptyStateWidget(
                        icon: Icons.lightbulb_outline_rounded,
                        lottieAsset: AppAssets.animAllStable,
                        title: s.noTipsFound,
                        subtitle: s.noTipsFoundSub,
                        actionLabel: s.resetSearchAction,
                        onAction: () => _cubit.selectFilter(0),
                      )
                    else
                      ...tips.map(
                        (tip) => Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: HealthTipCard(
                            icon: tip.icon,
                            category: tip.category,
                            title: tip.title,
                            description: tip.description,
                          ),
                        ),
                      ),
                    SizedBox(height: 8.h),
                    Center(
                      child: Text(
                        s.healthTipsDisclaimer,
                        textAlign: TextAlign.center,
                        style: textTheme.labelSmall?.copyWith(fontSize: 11.sp, color: colors.secondaryText),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
