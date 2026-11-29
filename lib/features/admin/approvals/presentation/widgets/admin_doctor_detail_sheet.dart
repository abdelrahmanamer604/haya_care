import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/widgets/user_avatar_widget.dart';
import 'package:haya_care/l10n/app_localizations.dart';

String _docFileName(String path, S s) {
  if (path.trim().isEmpty) return s.adminNotUploaded;
  return path.split(RegExp(r'[/\\]')).last.replaceFirst('web_doc:', '');
}

Future<void> showAdminDoctorDetailSheet({
  required BuildContext context,
  required LocalUser doctor,
  required Future<void> Function() onToggleApproval,
}) async {
  final s = S.of(context)!;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appColors.cardBackground,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (ctx) {
      final colors = ctx.appColors;
      final textTheme = ctx.textTheme;
      final approved = doctor.isApproved;
      final rows = <(String, String)>[
        (s.email, doctor.email),
        (s.phoneNumber, doctor.phone.isNotEmpty ? doctor.phone : '—'),
        (s.medicalSpecialty, doctor.specialty.isNotEmpty ? doctor.specialty : '—'),
        (s.workplaceHospital, doctor.hospital.isNotEmpty ? doctor.hospital : '—'),
        (s.experienceYears, doctor.experience.isNotEmpty ? doctor.experience : '—'),
        (s.medicalLicenseNumber, doctor.licenseNumber.isNotEmpty ? doctor.licenseNumber : '—'),
      ];
      final docs = <(IconData, String, String)>[
        (Icons.badge_outlined, s.medicalLicenseFile, _docFileName(doctor.licenseFilePath, s)),
        (Icons.school_outlined, s.qualificationFile, _docFileName(doctor.qualificationFilePath, s)),
        (Icons.description_outlined, s.cvFileLabel, _docFileName(doctor.cvFilePath, s)),
      ];
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.9,
        minChildSize: 0.45,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
          children: [
            Row(
              children: [
                UserAvatarWidget(avatarPath: doctor.avatarPath, initials: doctor.initials, size: 52, backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.14), textColor: AppColors.primaryBlue),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.adminDoctorDetailsTitle, style: textTheme.labelSmall?.copyWith(color: AppColors.primaryBlue, fontWeight: FontWeight.bold)),
                      Text(doctor.fullName, style: textTheme.titleMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            ...rows.map((r) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(r.$1, style: textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
                      SizedBox(width: 12.w),
                      Flexible(child: Text(r.$2, textAlign: TextAlign.end, style: textTheme.bodySmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.w600))),
                    ],
                  ),
                )),
            if (doctor.bio.isNotEmpty) ...[
              SizedBox(height: 6.h),
              Text(doctor.bio, style: textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
            ],
            SizedBox(height: 14.h),
            Text(s.adminDoctorDocumentsTitle, style: textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
            SizedBox(height: 8.h),
            ...docs.map((d) => Container(
                  margin: EdgeInsets.only(bottom: 8.h),
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                  decoration: BoxDecoration(color: colors.inputBackground, borderRadius: BorderRadius.circular(12.r)),
                  child: Row(
                    children: [
                      Icon(d.$1, size: 18.sp, color: AppColors.primaryBlue),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.$2, style: textTheme.labelSmall?.copyWith(color: colors.secondaryText)),
                            Text(d.$3, maxLines: 1, overflow: TextOverflow.ellipsis, style: textTheme.bodySmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
            SizedBox(height: 12.h),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                await onToggleApproval();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: approved ? colors.inputBackground : AppColors.primaryBlue,
                foregroundColor: approved ? AppColors.heartRateRed : AppColors.white,
                elevation: 0,
              ),
              child: Text(approved ? s.adminRevokeAction : s.adminApproveAction),
            ),
          ],
        ),
      );
    },
  );
}
