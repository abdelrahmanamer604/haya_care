import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/profile/data/models/doctor_profile_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorProfessionalInfoCard extends StatelessWidget {
  final DoctorProfileModel profile;
  final VoidCallback onEditTap;

  const DoctorProfessionalInfoCard({super.key, required this.profile, required this.onEditTap});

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(s.doctorProfessionalInfoTitle, style: context.textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
              IconButton(onPressed: onEditTap, icon: Icon(Icons.edit_outlined, color: AppColors.orangeBadge, size: 19.sp), padding: EdgeInsets.zero, constraints: const BoxConstraints()),
            ],
          ),
          SizedBox(height: 10.h),
          _InfoRow(label: s.doctorSpecialtyLabel, value: profile.specialty),
          Divider(height: 18.h, color: colors.borderColor),
          _InfoRow(label: s.doctorClinicLabel, value: profile.clinic),
          Divider(height: 18.h, color: colors.borderColor),
          _InfoRow(label: s.doctorExperienceLabel, value: profile.experience),
          Divider(height: 18.h, color: colors.borderColor),
          _InfoRow(label: s.doctorLicenseLabel, value: profile.licenseNumber),
          Divider(height: 18.h, color: colors.borderColor),
          Text(s.doctorBioLabel, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
          SizedBox(height: 4.h),
          Text(profile.bio, style: context.textTheme.bodySmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
        SizedBox(width: 12.w),
        Flexible(child: Text(value, textAlign: TextAlign.end, style: context.textTheme.bodySmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold))),
      ],
    );
  }
}
