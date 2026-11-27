import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/profile/data/models/doctor_profile_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorAvailabilityCard extends StatelessWidget {
  final DoctorProfileModel profile;
  final ValueChanged<bool> onAvailabilityChanged;
  final ValueChanged<bool> onAlertsChanged;

  const DoctorAvailabilityCard({
    super.key,
    required this.profile,
    required this.onAvailabilityChanged,
    required this.onAlertsChanged,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(color: colors.cardBackground, borderRadius: BorderRadius.circular(18.r), border: Border.all(color: colors.borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.doctorAvailabilityTitle, style: context.textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          SizedBox(height: 10.h),
          _ToggleRow(
            title: s.doctorAvailableFollowUp,
            subtitle: s.doctorAvailableFollowUpSub,
            value: profile.isAvailable,
            onChanged: onAvailabilityChanged,
          ),
          Divider(height: 18.h, color: colors.borderColor),
          _ToggleRow(
            title: s.doctorPatientAlertsTitle,
            subtitle: s.doctorPatientAlertsSub,
            value: profile.alertsEnabled,
            onChanged: onAlertsChanged,
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({required this.title, required this.subtitle, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
              Text(subtitle, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.sp)),
            ],
          ),
        ),
        Switch.adaptive(value: value, activeThumbColor: AppColors.successGreen, onChanged: onChanged),
      ],
    );
  }
}
