import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_messages_state.dart';

class PatientMessagesCubit extends Cubit<PatientMessagesState> {
  PatientMessagesCubit() : super(const PatientMessagesState());

  void setSearchQuery(String query) => emit(state.copyWith(searchQuery: query));

  void clearSearch() => emit(state.copyWith(searchQuery: ''));

  List<MessageThreadModel> filterThreads(List<MessageThreadModel> all) {
    final q = state.searchQuery.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where((t) =>
            t.name.toLowerCase().contains(q) ||
            t.lastMessage.toLowerCase().contains(q))
        .toList();
  }
}
