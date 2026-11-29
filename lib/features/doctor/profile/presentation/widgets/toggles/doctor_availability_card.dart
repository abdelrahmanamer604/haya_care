import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/profile/data/models/doctor_profile_model.dart';
import 'package:haya_care/features/doctor/profile/presentation/widgets/toggles/doctor_toggle_row.dart';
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
          DoctorToggleRow(
            title: s.doctorAvailableFollowUp,
            subtitle: profile.isVerified
                ? s.doctorAvailableFollowUpSub
                : s.doctorLockedUntilApprovedMsg,
            value: profile.isVerified && profile.isAvailable,
            onChanged: profile.isVerified ? onAvailabilityChanged : null,
          ),
          Divider(height: 18.h, color: colors.borderColor),
          DoctorToggleRow(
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
