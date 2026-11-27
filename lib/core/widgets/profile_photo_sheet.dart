import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/local_image_helper.dart';
import 'package:haya_care/l10n/app_localizations.dart';

Future<void> showProfilePhotoSheet({
  required BuildContext context,
  required String avatarPath,
  required VoidCallback onCamera,
  required VoidCallback onGallery,
  VoidCallback? onDelete,
}) {
  final s = S.of(context)!;
  final colors = context.appColors;
  final hasPhoto = localImageExists(avatarPath);

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: colors.cardBackground,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.profilePhotoTitle, style: context.textTheme.titleMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
            SizedBox(height: 8.h),
            if (hasPhoto)
              ListTile(
                leading: Icon(Icons.visibility_outlined, color: AppColors.primaryBlue),
                title: Text(s.viewPhotoAction, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _showFullPhoto(context, avatarPath);
                },
              ),
            ListTile(
              leading: Icon(Icons.camera_alt_outlined, color: AppColors.splashBackground),
              title: Text(s.takePhotoCameraAction, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy)),
              onTap: () {
                Navigator.of(ctx).pop();
                onCamera();
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library_outlined, color: AppColors.orangeBadge),
              title: Text(s.chooseFromGalleryAction, style: context.textTheme.bodyMedium?.copyWith(color: colors.brandNavy)),
              onTap: () {
                Navigator.of(ctx).pop();
                onGallery();
              },
            ),
            if (hasPhoto && onDelete != null)
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: AppColors.heartRateRed),
                title: Text(s.removePhotoAction, style: context.textTheme.bodyMedium?.copyWith(color: AppColors.heartRateRed)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  onDelete();
                },
              ),
          ],
        ),
      ),
    ),
  );
}

void _showFullPhoto(BuildContext context, String path) {
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.splashBackground,
      insetPadding: EdgeInsets.all(16.w),
      child: Stack(
        children: [
          InteractiveViewer(child: buildLocalImageWidget(path)),
          PositionedDirectional(
            top: 8,
            end: 8,
            child: IconButton(
              onPressed: () => Navigator.of(ctx).pop(),
              icon: const Icon(Icons.close_rounded, color: AppColors.white),
            ),
          ),
        ],
      ),
    ),
  );
}
