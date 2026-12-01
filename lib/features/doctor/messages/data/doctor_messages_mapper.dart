import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_care_models.dart';
import 'package:haya_care/core/local_store/local_chat_read_store.dart';
import 'package:haya_care/features/doctor/messages/data/models/doctor_message_models.dart';
import 'package:intl/intl.dart';

class DoctorMessagesMapper {
  DoctorMessagesMapper._();

  static String _formatText(String raw) {
    if (raw.startsWith('__VITAL__|')) {
      final p = raw.split('|');
      if (p.length >= 4) return '${p[1]}: ${p[2]} (${p[3]})';
    }
    return raw;
  }

  static Future<DoctorMessageThreadModel> buildThread({
    required CareRequestRecord req,
    required String doctorId,
  }) async {
    final patientUser = await LocalAuthStore.getUserById(req.patientId);
    final rawMsgs = await LocalCareBridge.getMessages(req.patientId, doctorId);
    final peerLastRead = await LocalChatReadStore.getPeerLastRead(
      patientId: req.patientId,
      doctorId: doctorId,
      peerRole: 'patient',
    );
    final mapped = rawMsgs.map((m) {
      final dt = DateTime.tryParse(m.timestampIso) ?? DateTime.now();
      final seen = m.senderRole == 'doctor' &&
          peerLastRead != null &&
          !dt.isAfter(peerLastRead);
      return DoctorChatMessageModel(
        id: m.id,
        text: _formatText(m.text),
        dayLabel: DateFormat('EEEE').format(dt),
        timeLabel: DateFormat('h:mm a').format(dt),
        isFromDoctor: m.senderRole == 'doctor',
        isSeen: seen,
        replyToText: m.replyToText != null ? _formatText(m.replyToText!) : null,
      );
    }).toList();
    final last = mapped.isNotEmpty ? mapped.last : null;
    final unread = await LocalChatReadStore.getUnreadForThread(
      patientId: req.patientId,
      doctorId: doctorId,
      readerRole: 'doctor',
    );
    return DoctorMessageThreadModel(
      id: req.patientId,
      initials: _initials(req.patientName),
      patientName: req.patientName,
      lastMessage: last?.text ?? '',
      timeAgo: last?.timeLabel ?? '',
      unreadCount: unread,
      peerLastSeenIso: patientUser?.lastSeenIso ?? '',
      peerAvatarPath: patientUser?.avatarPath ?? '',
      messages: mapped,
    );
  }

  static String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts.isNotEmpty
        ? parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase()
        : 'P';
  }
}
