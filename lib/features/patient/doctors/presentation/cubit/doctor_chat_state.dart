import 'package:haya_care/features/patient/doctors/data/models/chat_message_model.dart';

class DoctorChatState {
  final List<ChatMessageModel> messages;
  const DoctorChatState({this.messages = const []});
}
