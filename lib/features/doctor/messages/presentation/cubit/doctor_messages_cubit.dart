import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_care_models.dart';
import 'package:haya_care/core/local_store/local_chat_read_store.dart';
import 'package:haya_care/features/doctor/messages/data/models/doctor_message_models.dart';
import 'package:haya_care/features/doctor/messages/data/repositories/doctor_messages_repository_impl.dart';
import 'package:haya_care/features/doctor/messages/domain/repositories/doctor_messages_repository.dart';
import 'package:haya_care/features/doctor/messages/presentation/cubit/doctor_messages_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class DoctorMessagesCubit extends Cubit<DoctorMessagesState> {
  final DoctorMessagesRepository _repository;
  String _query = '';
  DoctorChatMessageModel? _replyingTo;
  String _doctorId = '';
  String _doctorInitials = 'DR';
  String _doctorAvatarPath = '';
  S? _lastS;

  DoctorMessagesCubit({DoctorMessagesRepository? repository})
      : _repository = repository ?? DoctorMessagesRepositoryImpl(),
        super(const DoctorMessagesState()) {
    LocalCareBridge.revision.addListener(_reload);
    LocalAuthStore.revision.addListener(_reload);
    LocalChatReadStore.revision.addListener(_reload);
  }

  void _reload() {
    if (_lastS != null) syncLocalThreads(_lastS!);
  }

  Future<void> syncLocalThreads(S s) async {
    _lastS = s;
    final user = await LocalAuthStore.getCurrentUser();
    if (user == null || user.role != 'doctor') return;
    _doctorId = user.id;
    _doctorInitials = user.initials;
    _doctorAvatarPath = user.avatarPath;
    final allReqs = await LocalCareBridge.getAllRequests();
    final accepted = allReqs
        .where((r) => r.doctorId == _doctorId && r.status == 'accepted')
        .toList();

    for (final req in accepted) {
      final patientUser = await LocalAuthStore.getUserById(req.patientId);
      final rawMsgs = await LocalCareBridge.getMessages(req.patientId, _doctorId);
      final mapped = rawMsgs.map((m) {
        final dt = DateTime.tryParse(m.timestampIso) ?? DateTime.now();
        return DoctorChatMessageModel(
          id: m.id,
          text: m.text,
          dayLabel: DateFormat('EEEE').format(dt),
          timeLabel: DateFormat('h:mm a').format(dt),
          isFromDoctor: m.senderRole == 'doctor',
          replyToText: m.replyToText,
        );
      }).toList();
      final last = mapped.isNotEmpty ? mapped.last : null;
      final unread = await LocalChatReadStore.getUnreadForThread(patientId: req.patientId, doctorId: _doctorId, readerRole: 'doctor');
      _repository.receiveThread(DoctorMessageThreadModel(
        id: req.patientId,
        initials: _initials(req.patientName),
        patientName: req.patientName,
        lastMessage: last?.text ?? '',
        timeAgo: last?.timeLabel ?? '',
        unreadCount: unread,
        peerLastSeenIso: patientUser?.lastSeenIso ?? '',
        peerAvatarPath: patientUser?.avatarPath ?? '',
        messages: mapped,
      ));
    }
    if (!isClosed) _emitState();
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts.isNotEmpty ? parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase() : 'P';
  }

  void _emitState() {
    final all = _repository.getThreads();
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? all
        : all.where((t) => t.patientName.toLowerCase().contains(q) || t.lastMessage.toLowerCase().contains(q)).toList();
    emit(DoctorMessagesState(
      allThreads: all, filteredThreads: filtered, searchQuery: _query,
      replyingTo: _replyingTo, doctorInitials: _doctorInitials, doctorAvatarPath: _doctorAvatarPath,
    ));
  }

  void loadDemoIncoming(S s) => syncLocalThreads(s);

  void setSearchQuery(String query) {
    _query = query;
    _emitState();
  }

  void resetSearch() {
    _query = '';
    _emitState();
  }

  void setReplyingTo(DoctorChatMessageModel? msg) {
    _replyingTo = msg;
    _emitState();
  }

  Future<void> markRead(String threadId) async {
    if (_doctorId.isNotEmpty) {
      await LocalChatReadStore.markRead(threadId, _doctorId, 'doctor');
    }
    final t = state.findById(threadId);
    if (t == null || t.unreadCount == 0) return;
    _repository.receiveThread(t.copyWith(unreadCount: 0));
    _emitState();
  }

  Future<void> sendMessage(String threadId, String rawText, String localeName) async {
    final text = rawText.trim();
    if (text.isEmpty || _doctorId.isEmpty) return;
    await LocalAuthStore.touchLastSeen();
    final reply = _replyingTo?.text;
    _replyingTo = null;
    await LocalCareBridge.sendMessage(LocalChatMessage(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      patientId: threadId,
      doctorId: _doctorId,
      senderRole: 'doctor',
      text: text,
      timestampIso: DateTime.now().toIso8601String(),
      replyToText: reply,
    ));
    await LocalChatReadStore.markRead(threadId, _doctorId, 'doctor');
    if (_lastS != null) await syncLocalThreads(_lastS!);
  }

  Future<void> clearChat(String threadId) async {
    if (_doctorId.isEmpty) return;
    _replyingTo = null;
    await LocalCareBridge.clearChat(threadId, _doctorId);
    if (_lastS != null) await syncLocalThreads(_lastS!);
  }

  @override
  Future<void> close() {
    LocalCareBridge.revision.removeListener(_reload);
    LocalAuthStore.revision.removeListener(_reload);
    LocalChatReadStore.revision.removeListener(_reload);
    return super.close();
  }
}
