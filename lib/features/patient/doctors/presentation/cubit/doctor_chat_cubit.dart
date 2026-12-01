import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_admin_config.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_care_models.dart';
import 'package:haya_care/core/local_store/local_chat_read_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/doctors/data/models/chat_message_model.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/doctor_chat_state.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/data/vital_doctor_alert_helper.dart';
import 'package:intl/intl.dart';

class DoctorChatCubit extends Cubit<DoctorChatState> {
  String _peerId = '';
  String _myId = '';
  bool _actingAsSupport = false;
  String _localeName = 'ar';
  ChatMessageModel? _replyingTo;

  DoctorChatCubit() : super(const DoctorChatState()) {
    LocalCareBridge.revision.addListener(_reload);
    LocalChatReadStore.revision.addListener(_reload);
    LocalAuthStore.revision.addListener(_reload);
  }

  void _reload() {
    if (_peerId.isNotEmpty && !isClosed) loadMessages(_peerId, localeName: _localeName);
  }

  String get _threadPatientId => _actingAsSupport ? _peerId : _myId;
  String get _threadDoctorId => _actingAsSupport ? LocalAdminConfig.superAdminId : _peerId;
  String get _myRole => _actingAsSupport ? 'doctor' : 'patient';
  String get _peerRole => _actingAsSupport ? 'patient' : 'doctor';

  Future<void> loadMessages(String doctorId, {String? localeName}) async {
    _peerId = doctorId;
    if (localeName != null) _localeName = localeName;
    final user = await LocalAuthStore.getCurrentUser();
    _myId = user?.id ?? 'guest';
    final peerUser = await LocalAuthStore.getUserById(_peerId);
    final isSuper = user?.isSuperAdmin == true || _myId == LocalAdminConfig.superAdminId;
    _actingAsSupport = isSuper && _peerId != LocalAdminConfig.superAdminId && peerUser?.role != 'doctor';

    if (user != null) await LocalChatReadStore.markRead(_threadPatientId, _threadDoctorId, _myRole);
    final raw = await LocalCareBridge.getMessages(_threadPatientId, _threadDoctorId);
    final peerLastRead = await LocalChatReadStore.getPeerLastRead(
      patientId: _threadPatientId, doctorId: _threadDoctorId, peerRole: _peerRole,
    );
    final mapped = raw.map((m) => _mapMessage(m, peerLastRead)).toList();
    if (!isClosed) {
      emit(DoctorChatState(
        messages: mapped, replyingTo: _replyingTo,
        peerLastSeenIso: peerUser?.lastSeenIso ?? '', peerAvatarPath: peerUser?.avatarPath ?? '',
        patientInitials: user?.initials ?? 'HC', patientAvatarPath: user?.avatarPath ?? '',
      ));
    }
  }

  ChatMessageModel _mapMessage(LocalChatMessage m, DateTime? peerLastRead) {
    final dt = DateTime.tryParse(m.timestampIso) ?? DateTime.now();
    final fromMe = m.senderRole == _myRole;
    final seen = fromMe && peerLastRead != null && !dt.isAfter(peerLastRead);
    final day = DateFormat('EEEE', _localeName).format(dt);
    final time = DateFormat('h:mm a', _localeName).format(dt);
    if (m.text.startsWith('__VITAL__|')) {
      final p = m.text.split('|');
      final title = p.length > 1 ? p[1] : '';
      final val = p.length > 2 ? p[2] : '';
      final st = p.length > 3 ? p[3] : '';
      return ChatMessageModel(
        id: m.id, isFromPatient: fromMe, isSeen: seen, type: ChatMessageType.vitalReading,
        text: '$title: $val ($st)', dayLabel: day, time: time,
        vitalTitle: title, vitalValue: val, vitalStatus: st,
      );
    }
    return ChatMessageModel(
      id: m.id, isFromPatient: fromMe, isSeen: seen, type: ChatMessageType.text,
      text: m.text, dayLabel: day, time: time, replyToText: m.replyToText,
    );
  }

  void setReplyingTo(ChatMessageModel? msg) {
    _replyingTo = msg;
    emit(DoctorChatState(
      messages: state.messages, replyingTo: _replyingTo,
      peerLastSeenIso: state.peerLastSeenIso, peerAvatarPath: state.peerAvatarPath,
      patientInitials: state.patientInitials, patientAvatarPath: state.patientAvatarPath,
    ));
  }

  Future<void> sendTextMessage(String text, String timeLabel) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _peerId.isEmpty) return;
    await LocalAuthStore.touchLastSeen();
    final reply = _replyingTo?.text;
    _replyingTo = null;
    await LocalCareBridge.sendMessage(LocalChatMessage(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      patientId: _threadPatientId, doctorId: _threadDoctorId, senderRole: _myRole,
      text: trimmed, timestampIso: DateTime.now().toIso8601String(), replyToText: reply,
    ));
    await loadMessages(_peerId);
  }

  Future<void> sendVitalCard({required String title, required String value, required String status, required String time}) =>
      sendTextMessage('__VITAL__|$title|$value|$status', time);

  Future<List<VitalReadingModel>> loadRecordedVitals() async {
    final uid = _threadPatientId;
    final raw = await LocalPatientDataStore.loadVitals(uid);
    final th = await LocalPatientDataStore.loadThresholds(uid);
    return raw.map((j) => VitalDoctorAlertHelper.fromJson(j, bpMax: th['bpMax'] ?? 135, sugarMax: th['sugarMax'] ?? 140)).toList();
  }

  Future<void> clearChat() async {
    if (_peerId.isEmpty) return;
    _replyingTo = null;
    await LocalCareBridge.clearChat(_threadPatientId, _threadDoctorId);
    if (!isClosed) emit(const DoctorChatState(messages: []));
  }

  @override
  Future<void> close() {
    LocalCareBridge.revision.removeListener(_reload);
    LocalChatReadStore.revision.removeListener(_reload);
    LocalAuthStore.revision.removeListener(_reload);
    return super.close();
  }
}
