import 'dart:io';
import 'package:flutter/services.dart';
import 'package:haya_care/core/local_store/local_admin_config.dart';

const _channel = MethodChannel('haya_care/launcher');

Future<void> launchAdminGmail({
  required String toEmail,
  String subject = LocalAdminConfig.superAdminName,
}) async {
  final trimmed = toEmail.trim();
  if (trimmed.isEmpty) return;
  if (Platform.isAndroid) {
    try {
      await _channel.invokeMethod('openGmail', {
        'to': trimmed,
        'subject': subject,
      });
      return;
    } catch (_) {}
  }
  final url =
      'https://mail.google.com/mail/?view=cm&fs=1&to=${Uri.encodeComponent(trimmed)}&su=${Uri.encodeComponent(subject)}';
  if (Platform.isWindows) {
    await Process.run('cmd', ['/c', 'start', '', url]);
  } else if (Platform.isMacOS) {
    await Process.run('open', [url]);
  } else if (Platform.isLinux) {
    await Process.run('xdg-open', [url]);
  }
}
