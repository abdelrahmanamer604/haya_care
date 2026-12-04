import 'package:haya_care/features/doctor/notifications/data/models/doctor_notification_model.dart';

class DoctorNotificationsState {
  final List<DoctorNotificationModel> items;
  final int unreadCount;

  const DoctorNotificationsState({
    this.items = const [],
    this.unreadCount = 0,
  });
}
