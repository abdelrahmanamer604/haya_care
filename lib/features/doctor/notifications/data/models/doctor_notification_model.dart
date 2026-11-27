import 'package:flutter/material.dart';

enum DoctorNotifSeverity { urgent, followUp, info }

class DoctorNotificationModel {
  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final IconData icon;
  final DoctorNotifSeverity severity;
  final bool isUnread;

  const DoctorNotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.icon,
    required this.severity,
    required this.isUnread,
  });

  DoctorNotificationModel copyWith({bool? isUnread}) => DoctorNotificationModel(
        id: id,
        title: title,
        body: body,
        timeAgo: timeAgo,
        icon: icon,
        severity: severity,
        isUnread: isUnread ?? this.isUnread,
      );
}
