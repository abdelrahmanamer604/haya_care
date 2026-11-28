import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_chat_read_store.dart';
import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';
import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_messages_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class PatientMessagesCubit extends Cubit<PatientMessagesState> {
  S? _lastS;

  PatientMessagesCubit() : super(const PatientMessagesState()) {
    LocalCareBridge.revision.addListener(_reload);
    LocalAuthStore.revision.addListener(_reload);
    LocalChatReadStore.revision.addListener(_reload);
  }

  void _reload() {
    if (_lastS != null) loadThreads(_lastS!);
  }

  Future<void> loadThreads(S s) async {
    _lastS = s;
    final patient = await LocalAuthStore.getCurrentUser();
    if (patient == null) return;
    final allReqs = await LocalCareBridge.getAllRequests();
    final accepted = allReqs
        .where((r) => r.patientId == patient.id && r.status == 'accepted')
        .toList();

    final entries = <PatientMessageEntry>[];
    for (final req in accepted) {
      final docUser = await LocalAuthStore.getUserById(req.doctorId);
      final msgs = await LocalCareBridge.getMessages(patient.id, req.doctorId);
      final unread = await LocalChatReadStore.getUnreadForThread(patientId: patient.id, doctorId: req.doctorId, readerRole: 'patient');
      final last = msgs.isNotEmpty ? msgs.last : null;
      final dt = last != null ? DateTime.tryParse(last.timestampIso) : null;
      final timeLabel = dt != null ? DateFormat('h:mm a', s.localeName).format(dt) : s.justNow;
      final initials = _initials(req.doctorName);
      final docAvatar = docUser?.avatarPath ?? '';
      entries.add(PatientMessageEntry(
        thread: MessageThreadModel(
          id: req.doctorId,
          name: req.doctorName,
          lastMessage: last?.text ?? s.doctorEmptyMessagesSub,
          time: timeLabel,
          unreadCount: unread,
          imagePath: docAvatar.isNotEmpty ? docAvatar : null,
          initials: initials,
        ),
        doctor: DoctorModel(
          id: req.doctorId,
          name: req.doctorName,
          initials: initials,
          avatarPath: docAvatar,
          specialty: req.doctorSpecialty.isNotEmpty
              ? req.doctorSpecialty
              : s.familyMedicine,
          specialtyTitle: req.doctorSpecialty.isNotEmpty
              ? req.doctorSpecialty
              : s.familyMedicine,
          filter: DoctorSpecialtyFilter.all,
          yearsExperience: 5,
          rating: 4.9,
          patientsCount: '0',
          availabilityStatus: s.docSamerAvailability,
          bio: '—',
          slots: const [],
        ),
      ));
    }
    if (!isClosed) emit(state.copyWith(entries: entries));
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts.isNotEmpty ? parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase() : 'DR';
  }

  void setSearchQuery(String query) => emit(state.copyWith(searchQuery: query));

  void clearSearch() => emit(state.copyWith(searchQuery: ''));

  List<PatientMessageEntry> filteredEntries() {
    final q = state.searchQuery.trim().toLowerCase();
    if (q.isEmpty) return state.entries;
    return state.entries
        .where((e) =>
            e.thread.name.toLowerCase().contains(q) ||
            e.thread.lastMessage.toLowerCase().contains(q))
        .toList();
  }

  @override
  Future<void> close() {
    LocalCareBridge.revision.removeListener(_reload);
    LocalAuthStore.revision.removeListener(_reload);
    LocalChatReadStore.revision.removeListener(_reload);
    return super.close();
  }
}
