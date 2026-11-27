import 'package:haya_care/features/patient/doctors/data/models/chat_message_model.dart';

class DoctorChatState {
  final List<ChatMessageModel> messages;
  final ChatMessageModel? replyingTo;
  final String? peerLastSeenIso;
  final String? patientInitials;

  const DoctorChatState({
    this.messages = const [],
    this.replyingTo,
    this.peerLastSeenIso,
    this.patientInitials,
  });
}
