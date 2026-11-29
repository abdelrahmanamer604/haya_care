enum ChatMessageType { text, vitalReading }

class ChatMessageModel {
  final String id;
  final bool isFromPatient;
  final bool isSeen;
  final ChatMessageType type;
  final String text;
  final String dayLabel;
  final String time;
  final String? replyToText;
  final String? vitalTitle;
  final String? vitalValue;
  final String? vitalStatus;

  const ChatMessageModel({
    required this.id,
    required this.isFromPatient,
    this.isSeen = false,
    required this.type,
    required this.text,
    this.dayLabel = '',
    required this.time,
    this.replyToText,
    this.vitalTitle,
    this.vitalValue,
    this.vitalStatus,
  });
}
