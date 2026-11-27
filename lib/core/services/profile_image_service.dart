import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:haya_care/core/utils/local_image_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

enum PickImageStatus { success, cancelled, permissionDenied }

class PickImageResult {
  final PickImageStatus status;
  final String? path;

  const PickImageResult({required this.status, this.path});
}

class ProfileImageService {
  ProfileImageService._();
  static final ImagePicker _picker = ImagePicker();

  static Future<bool> _ensurePermission(ImageSource source) async {
    if (kIsWeb) return true;
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      return status.isGranted || status.isLimited;
    }
    var status = await Permission.photos.request();
    if (status.isGranted || status.isLimited) return true;
    if (defaultTargetPlatform == TargetPlatform.android) {
      status = await Permission.storage.request();
      return status.isGranted;
    }
    return false;
  }

  static Future<PickImageResult> pickAndSave({
    required ImageSource source,
    required String userId,
  }) async {
    final allowed = await _ensurePermission(source);
    if (!allowed) {
      return const PickImageResult(status: PickImageStatus.permissionDenied);
    }
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: kIsWeb ? 70 : 85,
      maxWidth: kIsWeb ? 600 : 1024,
    );
    if (picked == null) {
      return const PickImageResult(status: PickImageStatus.cancelled);
    }
    final saved = await persistPickedImage(picked, userId);
    return PickImageResult(status: PickImageStatus.success, path: saved);
  }

  static Future<String?> pickAndSaveDocument({
    required String userId,
    required String prefix,
  }) async {
    final res = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (res.isEmpty) return null;
    return persistPickedDocument(res.first, userId, prefix);
  }

  static Future<void> deleteFile(String? path) => deleteLocalFile(path);
}
