import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_care_models.dart';
import 'package:haya_care/core/local_store/local_chat_read_store.dart';
import 'package:haya_care/features/patient/doctors/data/models/chat_message_model.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/doctor_chat_state.dart';
import 'package:intl/intl.dart';

class DoctorChatCubit extends Cubit<DoctorChatState> {
  String _doctorId = '';
  String _patientId = '';
  String _localeName = 'ar';
  ChatMessageModel? _replyingTo;

  DoctorChatCubit() : super(const DoctorChatState()) {
    LocalCareBridge.revision.addListener(_reload);
    LocalChatReadStore.revision.addListener(_reload);
  }

  void _reload() {
    if (_doctorId.isNotEmpty) loadMessages(_doctorId, localeName: _localeName);
  }

  Future<void> loadMessages(String doctorId, {String? localeName}) async {
    _doctorId = doctorId;
    if (localeName != null) _localeName = localeName;
    final user = await LocalAuthStore.getCurrentUser();
    _patientId = user?.id ?? 'guest';
    final docUser = await LocalAuthStore.getUserById(_doctorId);
    if (user != null) {
      await LocalChatReadStore.markRead(_patientId, _doctorId, 'patient');
    }
    final raw = await LocalCareBridge.getMessages(_patientId, _doctorId);
    final peerLastRead = await LocalChatReadStore.getPeerLastRead(
      patientId: _patientId,
      doctorId: _doctorId,
      peerRole: 'doctor',
    );
    final mapped = raw.map((m) {
      final dt = DateTime.tryParse(m.timestampIso) ?? DateTime.now();
      final seen = m.senderRole == 'patient' &&
          peerLastRead != null &&
          !dt.isAfter(peerLastRead);
      return ChatMessageModel(
        id: m.id,
        isFromPatient: m.senderRole == 'patient',
        isSeen: seen,
        type: ChatMessageType.text,
        text: m.text,
        dayLabel: DateFormat('EEEE', _localeName).format(dt),
        time: DateFormat('h:mm a', _localeName).format(dt),
        replyToText: m.replyToText,
      );
    }).toList();
    if (!isClosed) {
      emit(DoctorChatState(
        messages: mapped,
        replyingTo: _replyingTo,
        peerLastSeenIso: docUser?.lastSeenIso ?? '',
        peerAvatarPath: docUser?.avatarPath ?? '',
        patientInitials: user?.initials ?? 'HC',
        patientAvatarPath: user?.avatarPath ?? '',
      ));
    }
  }

  void setReplyingTo(ChatMessageModel? msg) {
    _replyingTo = msg;
    emit(DoctorChatState(
      messages: state.messages,
      replyingTo: _replyingTo,
      peerLastSeenIso: state.peerLastSeenIso,
    ));
  }

  Future<void> sendTextMessage(String text, String timeLabel) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _doctorId.isEmpty) return;
    if (_patientId.isEmpty) {
      final user = await LocalAuthStore.getCurrentUser();
      _patientId = user?.id ?? 'guest';
    }
    await LocalAuthStore.touchLastSeen();
    final reply = _replyingTo?.text;
    _replyingTo = null;
    await LocalCareBridge.sendMessage(LocalChatMessage(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      patientId: _patientId,
      doctorId: _doctorId,
      senderRole: 'patient',
      text: trimmed,
      timestampIso: DateTime.now().toIso8601String(),
      replyToText: reply,
    ));
    await loadMessages(_doctorId);
  }

  Future<void> sendVitalCard({
    required String title,
    required String value,
    required String status,
    required String time,
  }) async {
    await sendTextMessage('$title: $value ($status)', time);
  }

  Future<void> clearChat() async {
    if (_doctorId.isEmpty) return;
    if (_patientId.isEmpty) {
      final user = await LocalAuthStore.getCurrentUser();
      _patientId = user?.id ?? 'guest';
    }
    _replyingTo = null;
    await LocalCareBridge.clearChat(_patientId, _doctorId);
    if (!isClosed) emit(const DoctorChatState(messages: []));
  }

  @override
  Future<void> close() {
    LocalCareBridge.revision.removeListener(_reload);
    LocalChatReadStore.revision.removeListener(_reload);
    return super.close();
  }
}
