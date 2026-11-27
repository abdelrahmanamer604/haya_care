import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/dashboard/data/models/doctor_dashboard_models.dart';
import 'package:haya_care/features/doctor/shared/presentation/widgets/doctor_empty_state_animation.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorTriageSection extends StatelessWidget {
  final List<DoctorTriagePatientModel> patients;
  final VoidCallback onViewAllTap;
  final ValueChanged<DoctorTriagePatientModel> onPatientTap;

  const DoctorTriageSection({
    super.key,
    required this.patients,
    required this.onViewAllTap,
    required this.onPatientTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.doctorTriageTitle, style: context.textTheme.titleMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                  Text(s.doctorTriageSubtitle, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.sp)),
                ],
              ),
            ),
            TextButton(
              onPressed: onViewAllTap,
              child: Text(s.doctorViewAll, style: context.textTheme.labelMedium?.copyWith(color: AppColors.orangeBadge, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        if (patients.isEmpty)
          DoctorEmptyStateAnimation(
            type: DoctorEmptyAnimationType.noTriage,
            title: s.doctorEmptyTriageTitle,
            subtitle: s.doctorEmptyTriageSub,
          )
        else
          ...patients.map((p) => _buildCard(context, s, p)),
      ],
    );
  }

  Widget _buildCard(BuildContext context, S s, DoctorTriagePatientModel p) {
    final colors = context.appColors;
    final (badgeColor, badgeText) = switch (p.priority) {
      DoctorTriagePriority.high => (AppColors.heartRateRed, s.doctorPriorityHigh),
      DoctorTriagePriority.medium => (AppColors.warningAmber, s.doctorPriorityMedium),
      DoctorTriagePriority.silent3Days => (AppColors.orangeBadge, s.doctorSilent3DaysBadge),
    };
    return InkWell(
      onTap: () => onPatientTap(p),
      borderRadius: BorderRadius.circular(15.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(color: colors.borderColor),
          boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 8, offset: Offset(0, 3))],
        ),
        child: Row(
          children: [
            Container(
              width: 46.w,
              height: 46.w,
              decoration: BoxDecoration(color: colors.navySurface, borderRadius: BorderRadius.circular(14.r)),
              alignment: Alignment.center,
              child: Text(p.initials, style: context.textTheme.labelLarge?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                  Text('${p.readingSummary} · ${p.timeAgo}', style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.sp)),
                  Text(p.actionHint, style: context.textTheme.labelSmall?.copyWith(color: AppColors.orangeBadge, fontSize: 10.sp)),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20.r)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 6.w, height: 6.w, decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle)),
                  SizedBox(width: 4.w),
                  Text(badgeText, style: context.textTheme.labelSmall?.copyWith(color: badgeColor, fontWeight: FontWeight.bold, fontSize: 10.sp)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
