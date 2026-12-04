import 'package:haya_care/features/doctor/messages/data/models/doctor_message_models.dart';
import 'package:haya_care/l10n/app_localizations.dart';

/// Contract for Doctor <-> Patient / Admin messages.
/// Starts empty until real messages arrive from Patient or Admin/Support.
abstract class DoctorMessagesRepository {
  List<DoctorMessageThreadModel> getThreads();
  void receiveThread(DoctorMessageThreadModel thread);
  void replaceThreads(List<DoctorMessageThreadModel> threads);
  void loadDemoThreads(S s);
}
