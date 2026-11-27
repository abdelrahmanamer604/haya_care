import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_care_models.dart';
import 'package:haya_care/features/patient/doctors/data/models/chat_message_model.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/doctor_chat_state.dart';
import 'package:intl/intl.dart';

class DoctorChatCubit extends Cubit<DoctorChatState> {
  String _doctorId = '';
  String _patientId = '';

  DoctorChatCubit() : super(const DoctorChatState()) {
    LocalCareBridge.revision.addListener(_reload);
  }

  void _reload() {
    if (_doctorId.isNotEmpty) loadMessages(_doctorId);
  }

  Future<void> loadMessages(String doctorId) async {
    _doctorId = doctorId;
    final user = await LocalAuthStore.getCurrentUser();
    _patientId = user?.id ?? 'guest';
    final raw = await LocalCareBridge.getMessages(_patientId, _doctorId);
    final mapped = raw.map((m) {
      final dt = DateTime.tryParse(m.timestampIso) ?? DateTime.now();
      return ChatMessageModel(
        id: m.id,
        isFromPatient: m.senderRole == 'patient',
        type: ChatMessageType.text,
        text: m.text,
        time: DateFormat('h:mm a').format(dt),
      );
    }).toList();
    if (!isClosed) emit(DoctorChatState(messages: mapped));
  }

  Future<void> sendTextMessage(String text, String timeLabel) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _doctorId.isEmpty) return;
    if (_patientId.isEmpty) {
      final user = await LocalAuthStore.getCurrentUser();
      _patientId = user?.id ?? 'guest';
    }
    await LocalCareBridge.sendMessage(LocalChatMessage(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      patientId: _patientId,
      doctorId: _doctorId,
      senderRole: 'patient',
      text: trimmed,
      timestampIso: DateTime.now().toIso8601String(),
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

  @override
  Future<void> close() {
    LocalCareBridge.revision.removeListener(_reload);
    return super.close();
  }
}
