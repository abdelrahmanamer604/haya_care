import 'package:flutter/services.dart';
import 'package:haya_care/core/local_store/local_admin_config.dart';

Future<void> launchAdminGmail({
  required String toEmail,
  String subject = LocalAdminConfig.superAdminName,
}) async {
  final trimmed = toEmail.trim();
  if (trimmed.isEmpty) return;
  await Clipboard.setData(ClipboardData(text: trimmed));
}
