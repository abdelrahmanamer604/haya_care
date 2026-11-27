import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/empty_state_widget.dart';
import 'package:haya_care/core/widgets/sticky_pull_header_scroll_view.dart';
import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/patient_doctors_cubit.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/patient_doctors_state.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctor_list_card.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctor_request_sheet.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctors_brand_header.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctors_search_and_filters.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientDoctorsScreen extends StatefulWidget {
  const PatientDoctorsScreen({super.key});

  @override
  State<PatientDoctorsScreen> createState() => _PatientDoctorsScreenState();
}

class _PatientDoctorsScreenState extends State<PatientDoctorsScreen> {
  final PatientDoctorsCubit _cubit = PatientDoctorsCubit();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      _cubit.setSearchQuery(_searchController.text);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit.loadAvailableDoctors(S.of(context)!);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        body: SafeArea(
          bottom: false,
          child: AdaptiveScaffoldWrapper(
            maxContentWidth: 440,
            child: BlocBuilder<PatientDoctorsCubit, PatientDoctorsState>(
              bloc: _cubit,
              builder: (context, state) {
                final filtered = _cubit.filterDoctors(state.availableDoctors);
                final isEmptyLibrary = state.availableDoctors.isEmpty && state.searchQuery.isEmpty;
                return StickyPullHeaderScrollView(
                  headerHeight: 48,
                  header: const DoctorsBrandHeader(),
                  children: [
                    SizedBox(height: 10.h),
                    Text(s.doctorsTitle, style: textTheme.headlineMedium?.copyWith(fontSize: 24.sp, fontWeight: FontWeight.bold, color: colors.brandNavy)),
                    SizedBox(height: 4.h),
                    Text(s.doctorsSubtitle, style: textTheme.bodySmall?.copyWith(fontSize: 13.sp, color: colors.secondaryText)),
                    SizedBox(height: 16.h),
                    DoctorsSearchAndFilters(
                      searchController: _searchController,
                      selectedFilter: state.selectedFilter,
                      onSearchChanged: _cubit.setSearchQuery,
                      onFilterSelected: _cubit.selectFilter,
                    ),
                    SizedBox(height: 16.h),
                    if (filtered.isEmpty)
                      EmptyStateWidget(
                        icon: Icons.person_search_outlined,
                        title: isEmptyLibrary ? s.noAvailableDoctorsTitle : s.noDoctorsFound,
                        subtitle: isEmptyLibrary ? s.noAvailableDoctorsSubtitle : s.noDoctorsFoundSub,
                        actionLabel: isEmptyLibrary ? null : s.resetSearchAction,
                        onAction: isEmptyLibrary
                            ? null
                            : () {
                                _searchController.clear();
                                _cubit.selectFilter(DoctorSpecialtyFilter.all);
                              },
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => SizedBox(height: 12.h),
                        itemBuilder: (_, index) {
                          final doctor = filtered[index];
                          return DoctorListCard(
                            doctor: doctor,
                            onTap: () => showDoctorRequestSheet(
                              context,
                              doctor: doctor,
                              existingRequest: state.requestsByDoctorId[doctor.id],
                              cubit: _cubit,
                            ),
                          );
                        },
                      ),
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
