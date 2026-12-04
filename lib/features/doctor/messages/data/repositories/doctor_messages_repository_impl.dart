import 'package:haya_care/features/doctor/messages/data/doctor_messages_demo_data.dart';
import 'package:haya_care/features/doctor/messages/data/models/doctor_message_models.dart';
import 'package:haya_care/features/doctor/messages/domain/repositories/doctor_messages_repository.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorMessagesRepositoryImpl implements DoctorMessagesRepository {
  final List<DoctorMessageThreadModel> _threads = [];

  @override
  List<DoctorMessageThreadModel> getThreads() => List.unmodifiable(_threads);

  @override
  void receiveThread(DoctorMessageThreadModel thread) {
    final idx = _threads.indexWhere((t) => t.id == thread.id);
    if (idx == -1) {
      _threads.insert(0, thread);
    } else {
      _threads[idx] = thread;
    }
  }

  @override
  void replaceThreads(List<DoctorMessageThreadModel> threads) {
    _threads
      ..clear()
      ..addAll(threads);
  }

  @override
  void loadDemoThreads(S s) {
    _threads
      ..clear()
      ..addAll(getDoctorMessagesDemo(s));
  }
}
