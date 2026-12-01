import 'package:flutter/material.dart';
import 'package:haya_care/features/doctor/notifications/data/models/doctor_notification_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class DoctorNotificationMapper {
  DoctorNotificationMapper._();

  static DoctorNotificationModel map(Map<String, dynamic> m, S s) {
    final type = m['type'] as String? ?? 'careRequest';
    final name = m['patientName'] as String? ?? '';
    final dt = DateTime.tryParse(m['timestampIso'] as String? ?? '');
    final timeAgo = dt != null
        ? DateFormat('h:mm a · d MMM', s.localeName).format(dt)
        : s.justNow;
    final isUnread = m['isUnread'] as bool? ?? false;
    final id = m['id'] as String? ?? '';

    return switch (type) {
      'sosAlert' => DoctorNotificationModel(
          id: id, title: s.doctorNotifSosTitle, body: s.doctorNotifSosBody(name),
          timeAgo: timeAgo, icon: Icons.emergency_outlined,
          severity: DoctorNotifSeverity.urgent, isUnread: isUnread,
        ),
      'criticalReading' => DoctorNotificationModel(
          id: id, title: '${s.doctorNotifUrgentTitle} · ${s.criticalStatus}',
          body: m['body'] as String? ?? name, timeAgo: timeAgo,
          icon: Icons.warning_amber_rounded, severity: DoctorNotifSeverity.urgent,
          isUnread: isUnread,
        ),
      'followUpReading' => DoctorNotificationModel(
          id: id, title: '${s.doctorNotifUrgentTitle} · ${s.followUpStatus}',
          body: m['body'] as String? ?? name, timeAgo: timeAgo,
          icon: Icons.monitor_heart_outlined, severity: DoctorNotifSeverity.followUp,
          isUnread: isUnread,
        ),
      'patientMessage' => DoctorNotificationModel(
          id: id, title: s.doctorNotifMsgTitle(name), body: m['body'] as String? ?? '',
          timeAgo: timeAgo, icon: Icons.chat_bubble_outline_rounded,
          severity: DoctorNotifSeverity.followUp, isUnread: isUnread,
        ),
      'accountApproved' => DoctorNotificationModel(
          id: id, title: s.doctorNotifApprovedTitle, body: s.doctorNotifApprovedBody,
          timeAgo: timeAgo, icon: Icons.verified_outlined,
          severity: DoctorNotifSeverity.info, isUnread: isUnread,
        ),
      'accountRevoked' => DoctorNotificationModel(
          id: id, title: s.doctorNotifRevokedTitle, body: s.doctorNotifRevokedBody,
          timeAgo: timeAgo, icon: Icons.gpp_maybe_outlined,
          severity: DoctorNotifSeverity.followUp, isUnread: isUnread,
        ),
      _ => DoctorNotificationModel(
          id: id, title: s.doctorNotifCareReqTitle, body: s.doctorNotifCareReqBody(name),
          timeAgo: timeAgo, icon: Icons.person_add_alt_1_outlined,
          severity: DoctorNotifSeverity.info, isUnread: isUnread,
        ),
    };
  }
}
