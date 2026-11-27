import 'package:haya_care/features/doctor/messages/data/models/doctor_message_models.dart';

class DoctorMessagesState {
  final List<DoctorMessageThreadModel> allThreads;
  final List<DoctorMessageThreadModel> filteredThreads;
  final String searchQuery;
  final DoctorChatMessageModel? replyingTo;

  const DoctorMessagesState({
    this.allThreads = const [],
    this.filteredThreads = const [],
    this.searchQuery = '',
    this.replyingTo,
  });

  DoctorMessageThreadModel? findById(String id) {
    final idx = allThreads.indexWhere((t) => t.id == id);
    return idx == -1 ? null : allThreads[idx];
  }
}
