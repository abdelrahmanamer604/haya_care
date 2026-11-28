import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/routing/routes.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/app_button.dart';
import 'package:haya_care/core/widgets/sticky_pull_header_scroll_view.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/presentation/cubit/patient_vitals_cubit.dart';
import 'package:haya_care/features/patient/vitals/presentation/cubit/patient_vitals_state.dart';
import 'package:haya_care/features/patient/vitals/presentation/widgets/add_reading/add_vital_reading_sheet.dart';
import 'package:haya_care/features/patient/vitals/presentation/widgets/main/vitals_date_dropdown.dart';
import 'package:haya_care/features/patient/vitals/presentation/widgets/main/vitals_header.dart';
import 'package:haya_care/features/patient/vitals/presentation/widgets/main/vitals_readings_list.dart';
import 'package:haya_care/features/patient/vitals/presentation/widgets/main/vitals_tab_bar.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientVitalsScreen extends StatefulWidget {
  final PatientVitalsCubit? cubit;

  const PatientVitalsScreen({super.key, this.cubit});

  @override
  State<PatientVitalsScreen> createState() => _PatientVitalsScreenState();
}

class _PatientVitalsScreenState extends State<PatientVitalsScreen> {
  late final PatientVitalsCubit _cubit;
  late final bool _ownsCubit;

  @override
  void initState() {
    super.initState();
    _ownsCubit = widget.cubit == null;
    _cubit = widget.cubit ?? PatientVitalsCubit();
  }

  @override
  void dispose() {
    if (_ownsCubit) _cubit.close();
    super.dispose();
  }

  void _openAddReadingSheet(S s, {VitalReadingModel? initialReading}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => AddVitalReadingSheet(
        category: _cubit.state.selectedCategory,
        initialReading: initialReading,
        onSave: (value, note, measuredAt) {
          if (initialReading != null) {
            _cubit.updateReading(
              original: initialReading,
              value: value,
              note: note,
              measuredAt: measuredAt,
            );
          } else {
            _cubit.addReading(
              s: s,
              value: value,
              note: note,
              measuredAt: measuredAt,
            );
          }
        },
        onDelete: initialReading != null
            ? () {
                _cubit.deleteReading(initialReading.id);
                Navigator.of(context).pop();
                AppFeedback.showSuccess(context, s.readingDeletedSuccess);
              }
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final textTheme = context.textTheme;
    final colors = context.appColors;

    return BlocBuilder<PatientVitalsCubit, PatientVitalsState>(
      bloc: _cubit,
      builder: (context, state) {
        final readings = _cubit.filteredReadings(s);
        return Scaffold(
          backgroundColor: context.theme.scaffoldBackgroundColor,
          body: SafeArea(
            bottom: false,
            child: AdaptiveScaffoldWrapper(
              maxContentWidth: 440,
              child: StickyPullHeaderScrollView(
                headerHeight: 56,
                header: VitalsHeader(
                  onAnalyticsTap: () =>
                      Navigator.of(context).pushNamed(Routes.patientAnalytics),
                ),
                children: [
                  SizedBox(height: 10.h),
                  Text(
                    s.vitalsNav,
                    style: textTheme.headlineMedium?.copyWith(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.bold,
                      color: colors.brandNavy,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    s.readingsHistorySubtitle,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.5.sp,
                      color: colors.secondaryText,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  VitalsTabBar(
                    selectedCategory: state.selectedCategory,
                    onChanged: _cubit.selectCategory,
                  ),
                  SizedBox(height: 14.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.readingsCount(readings.length),
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 12.sp,
                          color: colors.secondaryText,
                        ),
                      ),
                      VitalsDateDropdown(
                        selectedFilter: state.selectedFilter,
                        onChanged: _cubit.selectFilter,
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  VitalsReadingsList(
                    readings: readings,
                    category: state.selectedCategory,
                    filter: state.selectedFilter,
                    onReadingTap: (r) =>
                        _openAddReadingSheet(s, initialReading: r),
                  ),
                  SizedBox(height: 18.h),
                  AppButton(
                    text: s.addReading,
                    variant: AppButtonVariant.orange,
                    leadingIcon: Icons.add_rounded,
                    width: double.infinity,
                    height: 50.h,
                    borderRadius: 16.r,
                    onPressed: () => _openAddReadingSheet(s),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
