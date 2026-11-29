import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/gmail_launcher.dart';
import 'package:haya_care/core/widgets/user_avatar_widget.dart';
import 'package:haya_care/features/admin/approvals/presentation/screens/admin_document_viewer_screen.dart';
import 'package:haya_care/l10n/app_localizations.dart';

String _docFileName(String path, S s) {
  if (path.trim().isEmpty) return s.adminNotUploaded;
  if (path.startsWith('data:application/pdf')) return 'PDF';
  if (path.startsWith('data:image/')) return 'Image';
  return path.split(RegExp(r'[/\\]')).last.replaceFirst('web_doc:', '');
}

Future<void> showAdminDoctorDetailSheet({
  required BuildContext context,
  required LocalUser doctor,
  required Future<void> Function() onApprove,
  required Future<void> Function() onRevoke,
  required Future<void> Function() onOpenChat,
}) async {
  final s = S.of(context)!;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appColors.cardBackground,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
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
      final docs = <(IconData, String, String, String)>[
        (Icons.badge_outlined, s.medicalLicenseFile, _docFileName(doctor.licenseFilePath, s), doctor.licenseFilePath),
        (Icons.school_outlined, s.qualificationFile, _docFileName(doctor.qualificationFilePath, s), doctor.qualificationFilePath),
        (Icons.description_outlined, s.cvFileLabel, _docFileName(doctor.cvFilePath, s), doctor.cvFilePath),
      ];
      return DraggableScrollableSheet(
        expand: false, initialChildSize: 0.78, maxChildSize: 0.92, minChildSize: 0.45,
        builder: (_, ctrl) => ListView(
          controller: ctrl, padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
          children: [
            Row(children: [
              UserAvatarWidget(avatarPath: doctor.avatarPath, initials: doctor.initials, size: 52, backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.14), textColor: AppColors.primaryBlue),
              SizedBox(width: 12.w),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.adminDoctorDetailsTitle, style: textTheme.labelSmall?.copyWith(color: AppColors.primaryBlue, fontWeight: FontWeight.bold)),
                Text(doctor.fullName, style: textTheme.titleMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
              ])),
            ]),
            SizedBox(height: 16.h),
            ...rows.map((r) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(r.$1, style: textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
                    SizedBox(width: 12.w),
                    Flexible(child: Text(r.$2, textAlign: TextAlign.end, style: textTheme.bodySmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.w600))),
                  ]),
                )),
            if (doctor.bio.isNotEmpty) ...[
              SizedBox(height: 6.h),
              Text(doctor.bio, style: textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
            ],
            SizedBox(height: 14.h),
            Text(s.adminDoctorDocumentsTitle, style: textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
            SizedBox(height: 8.h),
            ...docs.map((d) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12.r),
                      onTap: d.$4.isEmpty ? null : () => Navigator.of(ctx).push(MaterialPageRoute(builder: (_) => AdminDocumentViewerScreen(title: d.$2, filePath: d.$4))),
                      child: Container(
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
                            if (d.$4.isNotEmpty) Icon(Icons.open_in_new_rounded, size: 16.sp, color: AppColors.primaryBlue),
                          ],
                        ),
                      ),
                    ),
                  ),
                )),
            SizedBox(height: 12.h),
            if (approved) ...[
              ElevatedButton.icon(
                onPressed: () async { Navigator.of(ctx).pop(); await onOpenChat(); },
                icon: Icon(Icons.chat_bubble_outline_rounded, size: 18.sp),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, foregroundColor: AppColors.white, elevation: 0),
                label: Text(s.adminSendMessageAction),
              ),
              SizedBox(height: 10.h),
            ] else ...[
              ElevatedButton(
                onPressed: () async { Navigator.of(ctx).pop(); await onApprove(); },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue, foregroundColor: AppColors.white, elevation: 0),
                child: Text(s.adminApproveAction),
              ),
              SizedBox(height: 10.h),
            ],
            OutlinedButton.icon(
              onPressed: () => launchAdminGmail(toEmail: doctor.email),
              icon: Image.asset(ctx.googleLogoAsset, width: 18.w, height: 18.w),
              style: OutlinedButton.styleFrom(side: BorderSide(color: colors.borderColor), padding: EdgeInsets.symmetric(vertical: 12.h), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r))),
              label: Text(s.adminMessageGmailAction, style: textTheme.labelLarge?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
            ),
            if (approved) ...[
              SizedBox(height: 10.h),
              ElevatedButton(
                onPressed: () async { Navigator.of(ctx).pop(); await onRevoke(); },
                style: ElevatedButton.styleFrom(backgroundColor: colors.inputBackground, foregroundColor: AppColors.heartRateRed, elevation: 0),
                child: Text(s.adminRevokeAction),
              ),
            ],
          ],
        ),
      );
    },
  );
}
