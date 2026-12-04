class DoctorChatMessageModel {
  final String id;
  final String text;
  final String dayLabel;
  final String timeLabel;
  final bool isFromDoctor;
  final bool isSeen;
  final String? replyToText;

  const DoctorChatMessageModel({
    required this.id,
    required this.text,
    required this.dayLabel,
    required this.timeLabel,
    required this.isFromDoctor,
    this.isSeen = false,
    this.replyToText,
  });
}

class DoctorMessageThreadModel {
  final String id;
  final String initials;
  final String patientName;
  final String lastMessage;
  final String timeAgo;
  final int unreadCount;
  final String peerLastSeenIso;
  final String peerAvatarPath;
  final List<DoctorChatMessageModel> messages;

  const DoctorMessageThreadModel({
    required this.id,
    required this.initials,
    required this.patientName,
    required this.lastMessage,
    required this.timeAgo,
    required this.unreadCount,
    this.peerLastSeenIso = '',
    this.peerAvatarPath = '',
    required this.messages,
  });

  DoctorMessageThreadModel copyWith({
    String? lastMessage,
    String? timeAgo,
    int? unreadCount,
    String? peerLastSeenIso,
    String? peerAvatarPath,
    List<DoctorChatMessageModel>? messages,
  }) =>
      DoctorMessageThreadModel(
        id: id,
        initials: initials,
        patientName: patientName,
        lastMessage: lastMessage ?? this.lastMessage,
        timeAgo: timeAgo ?? this.timeAgo,
        unreadCount: unreadCount ?? this.unreadCount,
        peerLastSeenIso: peerLastSeenIso ?? this.peerLastSeenIso,
        peerAvatarPath: peerAvatarPath ?? this.peerAvatarPath,
        messages: messages ?? this.messages,
      );
}
