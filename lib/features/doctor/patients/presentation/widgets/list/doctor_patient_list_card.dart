import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorPatientListCard extends StatelessWidget {
  final DoctorPatientModel patient;
  final VoidCallback onTap;

  const DoctorPatientListCard({super.key, required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final (badgeColor, badgeLabel) = switch (patient.priority) {
      DoctorPatientPriority.high => (AppColors.heartRateRed, s.doctorStatusHigh),
      DoctorPatientPriority.medium => (AppColors.warningAmber, s.doctorStatusMedium),
      DoctorPatientPriority.normal => (AppColors.successGreen, s.doctorStatusNormal),
      DoctorPatientPriority.restricted => (colors.secondaryText, s.doctorStatusRestricted),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: colors.borderColor),
          boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 8, offset: Offset(0, 3))],
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(color: colors.navySurface, borderRadius: BorderRadius.circular(14.r)),
              alignment: Alignment.center,
              child: Text(patient.initials, style: context.textTheme.labelLarge?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(patient.name, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                  Text(patient.summary, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.5.sp)),
                  Text(patient.statusHint, style: context.textTheme.labelSmall?.copyWith(color: AppColors.orangeBadge, fontSize: 10.sp)),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20.r)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 6.w, height: 6.w, decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle)),
                  SizedBox(width: 4.w),
                  Text(badgeLabel, style: context.textTheme.labelSmall?.copyWith(color: badgeColor, fontWeight: FontWeight.bold, fontSize: 10.sp)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
