import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_chat_read_store.dart';
import 'package:haya_care/features/patient/profile/data/patient_messages_builder.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_messages_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientMessagesCubit extends Cubit<PatientMessagesState> {
  S? _lastS;

  PatientMessagesCubit() : super(const PatientMessagesState()) {
    LocalCareBridge.revision.addListener(_reload);
    LocalAuthStore.revision.addListener(_reload);
    LocalChatReadStore.revision.addListener(_reload);
  }

  void _reload() {
    if (_lastS != null && !isClosed) loadThreads(_lastS!);
  }

  Future<void> loadThreads(S s) async {
    _lastS = s;
    final patient = await LocalAuthStore.getCurrentUser();
    if (patient == null) return;
    final entries = await PatientMessagesBuilder.buildEntries(patient, s);
    if (!isClosed) emit(state.copyWith(entries: entries));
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
