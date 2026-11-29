import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

bool localImageExists(String path) {
  if (path.isEmpty) return false;
  if (path.startsWith('data:image')) return true;
  return File(path).existsSync();
}

ImageProvider? buildLocalImageProvider(String path) {
  if (path.isEmpty) return null;
  if (path.startsWith('data:image')) {
    final comma = path.indexOf(',');
    return comma == -1 ? null : MemoryImage(base64Decode(path.substring(comma + 1)));
  }
  final f = File(path);
  return f.existsSync() ? FileImage(f) : null;
}

Widget buildLocalImageWidget(String path, {BoxFit fit = BoxFit.contain}) {
  if (path.startsWith('data:image')) {
    final comma = path.indexOf(',');
    if (comma == -1) return const SizedBox.shrink();
    return Image.memory(base64Decode(path.substring(comma + 1)), fit: fit);
  }
  return Image.file(File(path), fit: fit);
}

Future<String> persistPickedImage(XFile picked, String userId) async {
  final docs = await getApplicationDocumentsDirectory();
  final dir = Directory('${docs.path}/avatars');
  if (!await dir.exists()) await dir.create(recursive: true);
  final dest = '${dir.path}/avatar_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
  await File(picked.path).copy(dest);
  return dest;
}

Future<String?> persistPickedDocument(
  PlatformFile file,
  String userId,
  String prefix,
) async {
  final srcPath = file.path;
  if (srcPath == null || srcPath.isEmpty) return null;
  final docs = await getApplicationDocumentsDirectory();
  final dir = Directory('${docs.path}/docs');
  if (!await dir.exists()) await dir.create(recursive: true);
  final ext = srcPath.split('.').last;
  final dest = '${dir.path}/${prefix}_${userId}_${DateTime.now().millisecondsSinceEpoch}.$ext';
  await File(srcPath).copy(dest);
  return dest;
}

Future<Uint8List?> readLocalFileBytes(String path) async {
  if (path.isEmpty) return null;
  if (path.startsWith('data:')) {
    final comma = path.indexOf(',');
    return comma == -1 ? null : base64Decode(path.substring(comma + 1));
  }
  final f = File(path);
  return await f.exists() ? f.readAsBytes() : null;
}

Future<void> deleteLocalFile(String? path) async {
  if (path == null || path.isEmpty || path.startsWith('data:')) return;
  final file = File(path);
  if (await file.exists()) await file.delete();
}
