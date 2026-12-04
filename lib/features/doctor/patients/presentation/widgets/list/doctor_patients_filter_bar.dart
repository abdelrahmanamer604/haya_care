import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/widgets/app_segmented_toggle.dart';
import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorPatientsFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final DoctorPatientFilter selectedFilter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<DoctorPatientFilter> onFilterChanged;

  const DoctorPatientsFilterBar({
    super.key,
    required this.searchController,
    required this.selectedFilter,
    required this.onSearchChanged,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Column(
      children: [
        TextField(
          controller: searchController,
          onChanged: onSearchChanged,
          decoration: InputDecoration(
            hintText: s.doctorSearchPatientHint,
            prefixIcon: Icon(Icons.person_search_outlined, color: colors.secondaryText, size: 20.sp),
            filled: true,
            fillColor: colors.cardBackground,
            contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r), borderSide: BorderSide(color: colors.borderColor)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r), borderSide: BorderSide(color: colors.borderColor)),
          ),
        ),
        SizedBox(height: 12.h),
        AppSegmentedToggle<DoctorPatientFilter>(
          height: 42.h,
          borderRadius: 14,
          fontSize: 11.5,
          selectedValue: selectedFilter,
          onChanged: onFilterChanged,
          options: [
            AppToggleOption(value: DoctorPatientFilter.all, label: s.doctorFilterAll),
            AppToggleOption(value: DoctorPatientFilter.needsFollowUp, label: s.doctorFilterFollowUp),
            AppToggleOption(value: DoctorPatientFilter.stable, label: s.doctorFilterStable),
          ],
        ),
      ],
    );
  }
}
