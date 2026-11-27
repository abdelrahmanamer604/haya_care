import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientDetailReadingsCard extends StatelessWidget {
  final DoctorPatientModel patient;

  const PatientDetailReadingsCard({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    if (!patient.hasConsented) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(color: colors.cardBackground, borderRadius: BorderRadius.circular(16.r), border: Border.all(color: colors.borderColor)),
        child: Row(
          children: [
            Icon(Icons.lock_outline_rounded, color: colors.secondaryText, size: 22.sp),
            SizedBox(width: 10.w),
            Expanded(child: Text(s.doctorRestrictedBanner, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText))),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.doctorLatestReadingsTitle, style: context.textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
        SizedBox(height: 8.h),
        ...patient.readings.map((r) => Container(
              margin: EdgeInsets.only(bottom: 8.h),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              decoration: BoxDecoration(color: colors.cardBackground, borderRadius: BorderRadius.circular(14.r), border: Border.all(color: colors.borderColor)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.label, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
                        Text('${r.value} ${r.unit}', style: context.textTheme.titleMedium?.copyWith(color: r.isAbnormal ? AppColors.heartRateRed : colors.brandNavy, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Text(r.timeAgo, style: context.textTheme.labelSmall?.copyWith(color: colors.secondaryText)),
                ],
              ),
            )),
        SizedBox(height: 10.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(color: colors.navySurface, borderRadius: BorderRadius.circular(14.r)),
          child: Text(
            '${s.doctorThresholdsSummary} (${patient.thresholdSetBy}): ${s.bloodPressure} ≤ ${patient.bpMaxThreshold} · ${s.bloodSugar} ≤ ${patient.sugarMaxThreshold}',
            style: context.textTheme.bodySmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.w600),
          ),
        ),
        if (patient.prescriptions.isNotEmpty) ...[
          SizedBox(height: 14.h),
          Text(s.doctorPrescriptionsTitle, style: context.textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          SizedBox(height: 6.h),
          ...patient.prescriptions.map((rx) => Container(
                margin: EdgeInsets.only(bottom: 6.h),
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(color: colors.cardBackground, borderRadius: BorderRadius.circular(14.r), border: Border.all(color: colors.borderColor)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(rx.medication, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                    Text('${rx.instructions} · ${rx.prescribedBy}', style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.sp)),
                  ],
                ),
              )),
        ],
        if (patient.privateNotes.isNotEmpty) ...[
          SizedBox(height: 14.h),
          Text(s.doctorPrivateNotesTitle, style: context.textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          SizedBox(height: 6.h),
          ...patient.privateNotes.map((n) => Container(
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 6.h),
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(color: colors.orangeSurface, borderRadius: BorderRadius.circular(12.r)),
                child: Text(n, style: context.textTheme.bodySmall?.copyWith(color: colors.primaryText)),
              )),
        ],
      ],
    );
  }
}
