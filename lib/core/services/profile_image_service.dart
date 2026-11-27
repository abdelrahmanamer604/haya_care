import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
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
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      return status.isGranted || status.isLimited;
    }
    var status = await Permission.photos.request();
    if (status.isGranted || status.isLimited) return true;
    if (Platform.isAndroid) {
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
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (picked == null) {
      return const PickImageResult(status: PickImageStatus.cancelled);
    }
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/avatars');
    if (!await dir.exists()) await dir.create(recursive: true);
    final dest =
        '${dir.path}/avatar_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(dest);
    return PickImageResult(status: PickImageStatus.success, path: dest);
  }

  static Future<void> deleteFile(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
