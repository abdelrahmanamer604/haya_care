import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/sticky_pull_header_scroll_view.dart';
import 'package:haya_care/features/doctor/patients/presentation/cubit/doctor_patients_cubit.dart';
import 'package:haya_care/features/doctor/patients/presentation/cubit/doctor_patients_state.dart';
import 'package:haya_care/features/doctor/patients/presentation/screens/doctor_patient_detail_screen.dart';
import 'package:haya_care/features/doctor/patients/presentation/widgets/list/doctor_patient_list_card.dart';
import 'package:haya_care/features/doctor/patients/presentation/widgets/list/doctor_patients_filter_bar.dart';
import 'package:haya_care/features/doctor/shared/presentation/widgets/doctor_empty_state_animation.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorPatientsScreen extends StatefulWidget {
  final DoctorPatientsCubit cubit;

  const DoctorPatientsScreen({super.key, required this.cubit});

  @override
  State<DoctorPatientsScreen> createState() => _DoctorPatientsScreenState();
}

class _DoctorPatientsScreenState extends State<DoctorPatientsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final cubit = widget.cubit;
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        body: SafeArea(
          bottom: false,
          child: AdaptiveScaffoldWrapper(
            maxContentWidth: 440,
            child: BlocBuilder<DoctorPatientsCubit, DoctorPatientsState>(
              bloc: cubit,
              builder: (context, state) {
                final items = state.filteredPatients;
                return StickyPullHeaderScrollView(
                  headerHeight: 42,
                  header: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.favorite_border_rounded, color: AppColors.orangeBadge, size: 20.sp),
                      SizedBox(width: 6.w),
                      RichText(
                        text: TextSpan(
                          style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: colors.brandNavy),
                          children: [const TextSpan(text: 'Haya'), TextSpan(text: 'Care', style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: AppColors.orangeBadge))],
                        ),
                      ),
                    ],
                  ),
                  children: [
                    Text(s.doctorPatientsNav, style: context.textTheme.headlineMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                    Text(s.doctorPatientsSubtitle, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
                    SizedBox(height: 14.h),
                    DoctorPatientsFilterBar(searchController: _searchCtrl, selectedFilter: state.selectedFilter, onSearchChanged: cubit.setSearchQuery, onFilterChanged: cubit.setFilter),
                    SizedBox(height: 16.h),
                    if (state.allPatients.isEmpty)
                      DoctorEmptyStateAnimation(type: DoctorEmptyAnimationType.noPatients, title: s.doctorEmptyPatientsTitle, subtitle: s.doctorEmptyPatientsSub)
                    else if (items.isEmpty)
                      DoctorEmptyStateAnimation(type: DoctorEmptyAnimationType.noSearchResults, title: s.doctorEmptySearchTitle, subtitle: s.doctorEmptySearchSub, actionLabel: s.resetSearchAction, onActionTap: () { _searchCtrl.clear(); cubit.resetSearchAndFilter(); })
                    else
                      ...items.map((p) => DoctorPatientListCard(patient: p, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorPatientDetailScreen(cubit: cubit, patientId: p.id))))),
                    SizedBox(height: 12.h),
                    Center(child: Text(s.doctorTriageSafetyNote, textAlign: TextAlign.center, style: context.textTheme.labelSmall?.copyWith(color: colors.secondaryText, fontSize: 10.sp))),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
