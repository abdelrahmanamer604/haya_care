import 'package:haya_care/features/doctor/notifications/data/models/doctor_notification_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

abstract class DoctorNotificationsRepository {
  Future<void> initIfNeeded(S s);
  Future<void> refresh(S s);
  List<DoctorNotificationModel> getNotifications();
  int get unreadCount;
  Future<void> pushReadingAlert(S s);
  Future<void> markRead(int index);
  Future<void> markAllRead();
  Future<void> clearRead();
}
