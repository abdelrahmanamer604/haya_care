import 'package:flutter/material.dart';
import 'package:haya_care/core/services/profile_image_service.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/widgets/profile_photo_sheet.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

void openProfilePhotoManager({
  required BuildContext context,
  required String avatarPath,
  required Future<PickImageResult> Function(ImageSource source) onPick,
  required Future<void> Function() onDelete,
}) {
  final s = S.of(context)!;
  Future<void> handlePick(ImageSource source) async {
    final res = await onPick(source);
    if (!context.mounted) return;
    if (res.status == PickImageStatus.success) {
      AppFeedback.showSuccess(context, s.photoUpdatedSuccess);
    } else if (res.status == PickImageStatus.permissionDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.permissionDeniedMsg),
          action: SnackBarAction(
            label: s.openSettingsAction,
            onPressed: openAppSettings,
          ),
        ),
      );
    }
  }

  showProfilePhotoSheet(
    context: context,
    avatarPath: avatarPath,
    onCamera: () => handlePick(ImageSource.camera),
    onGallery: () => handlePick(ImageSource.gallery),
    onDelete: () async {
      await onDelete();
      if (context.mounted) AppFeedback.showInfo(context, s.photoRemovedSuccess);
    },
  );
}
