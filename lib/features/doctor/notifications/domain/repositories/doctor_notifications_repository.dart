import 'package:haya_care/features/doctor/notifications/data/models/doctor_notification_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

abstract class DoctorNotificationsRepository {
  void initIfNeeded(S s);
  List<DoctorNotificationModel> getNotifications();
  int get unreadCount;
  void pushReadingAlert(S s);
  void markRead(int index);
  void markAllRead();
  void clearRead();
}
