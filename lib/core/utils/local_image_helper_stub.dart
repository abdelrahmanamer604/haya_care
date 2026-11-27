import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

bool localImageExists(String path) => path.startsWith('data:image');

ImageProvider? buildLocalImageProvider(String path) {
  if (!localImageExists(path)) return null;
  final comma = path.indexOf(',');
  if (comma == -1) return null;
  return MemoryImage(base64Decode(path.substring(comma + 1)));
}

Widget buildLocalImageWidget(String path, {BoxFit fit = BoxFit.contain}) {
  final comma = path.indexOf(',');
  if (comma == -1) return const SizedBox.shrink();
  return Image.memory(base64Decode(path.substring(comma + 1)), fit: fit);
}

Future<String> persistPickedImage(XFile picked, String userId) async {
  final bytes = await picked.readAsBytes();
  return 'data:image/jpeg;base64,${base64Encode(bytes)}';
}

Future<String?> persistPickedDocument(
  PlatformFile file,
  String userId,
  String prefix,
) async {
  return 'web_doc:${file.name}';
}

Future<void> deleteLocalFile(String? path) async {}
