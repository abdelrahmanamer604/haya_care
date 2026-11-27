import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/features/doctor/patients/presentation/cubit/doctor_patients_cubit.dart';
import 'package:haya_care/features/doctor/patients/presentation/cubit/doctor_patients_state.dart';
import 'package:haya_care/features/doctor/patients/presentation/widgets/detail/patient_detail_clinical_sheets.dart';
import 'package:haya_care/features/doctor/patients/presentation/widgets/detail/patient_detail_readings_card.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorPatientDetailScreen extends StatelessWidget {
  final DoctorPatientsCubit cubit;
  final String patientId;

  const DoctorPatientDetailScreen({super.key, required this.cubit, required this.patientId});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: AdaptiveScaffoldWrapper(
          maxContentWidth: 440,
          child: BlocBuilder<DoctorPatientsCubit, DoctorPatientsState>(
            bloc: cubit,
            builder: (context, state) {
              final patient = state.findById(patientId);
              if (patient == null) return const SizedBox.shrink();
              final toolsEnabled = patient.hasConsented && patient.isCareActive;
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(onPressed: () => Navigator.of(context).pop(), icon: Icon(context.backChevron, color: colors.brandNavy)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(patient.name, style: context.textTheme.titleLarge?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                              Text(s.doctorPatientDetailTitle, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    PatientDetailReadingsCard(patient: patient),
                    if (toolsEnabled) ...[
                      SizedBox(height: 18.h),
                      Text(s.doctorClinicalToolsTitle, style: context.textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                      SizedBox(height: 10.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 10.h,
                        children: [
                          _ToolButton(icon: Icons.medication_outlined, label: s.doctorAddPrescriptionBtn, onTap: () => showAddPrescriptionSheet(context, cubit, patient)),
                          _ToolButton(icon: Icons.tune_rounded, label: s.doctorSetThresholdsBtn, onTap: () => showDoctorThresholdsSheet(context, cubit, patient)),
                          _ToolButton(icon: Icons.note_alt_outlined, label: s.doctorPrivateNotesBtn, onTap: () => showPrivateNoteSheet(context, cubit, patient)),
                          _ToolButton(icon: Icons.bolt_rounded, label: s.doctorQuickReplyBtn, onTap: () => AppFeedback.showSuccess(context, s.doctorQuickReplySample)),
                        ],
                      ),
                      SizedBox(height: 18.h),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            cubit.endCareRelation(patient.id);
                            Navigator.of(context).pop();
                            AppFeedback.showInfo(context, s.doctorCareEndedMsg);
                          },
                          style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.heartRateRed), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r))),
                          child: Text(s.doctorEndCareBtn, style: context.textTheme.labelLarge?.copyWith(color: AppColors.heartRateRed, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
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

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ToolButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(color: colors.cardBackground, borderRadius: BorderRadius.circular(14.r), border: Border.all(color: colors.borderColor)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.orangeBadge, size: 18.sp),
            SizedBox(width: 6.w),
            Text(label, style: context.textTheme.labelMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
