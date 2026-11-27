import 'package:flutter/material.dart';
import 'package:haya_care/features/doctor/notifications/data/models/doctor_notification_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

List<DoctorNotificationModel> getDoctorNotificationsDemo(S s) => [
      DoctorNotificationModel(
        id: 'dn_1',
        title: s.doctorNotifUrgentTitle,
        body: s.doctorNotifUrgentBody,
        timeAgo: s.doctorDemoPatient1Time,
        icon: Icons.warning_amber_rounded,
        severity: DoctorNotifSeverity.urgent,
        isUnread: true,
      ),
      DoctorNotificationModel(
        id: 'dn_2',
        title: s.doctorNotifRequestTitle,
        body: s.doctorNotifRequestBody,
        timeAgo: s.doctorDemoReq1Time,
        icon: Icons.person_add_alt_1_outlined,
        severity: DoctorNotifSeverity.followUp,
        isUnread: true,
      ),
      DoctorNotificationModel(
        id: 'dn_3',
        title: s.doctorNotifMsgTitle,
        body: s.doctorNotifMsgBody,
        timeAgo: s.doctorDemoPatient2Time,
        icon: Icons.mail_outline_rounded,
        severity: DoctorNotifSeverity.info,
        isUnread: true,
      ),
      DoctorNotificationModel(
        id: 'dn_4',
        title: s.doctorNotifApprovalTitle,
        body: s.doctorNotifApprovalBody,
        timeAgo: s.doctorDemoAct3Time,
        icon: Icons.verified_user_outlined,
        severity: DoctorNotifSeverity.info,
        isUnread: false,
      ),
    ];
