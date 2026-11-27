import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';
import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';

class PatientMessageEntry {
  final MessageThreadModel thread;
  final DoctorModel doctor;

  const PatientMessageEntry({
    required this.thread,
    required this.doctor,
  });
}

class PatientMessagesState {
  final String searchQuery;
  final List<PatientMessageEntry> entries;

  const PatientMessagesState({
    this.searchQuery = '',
    this.entries = const [],
  });

  PatientMessagesState copyWith({
    String? searchQuery,
    List<PatientMessageEntry>? entries,
  }) {
    return PatientMessagesState(
      searchQuery: searchQuery ?? this.searchQuery,
      entries: entries ?? this.entries,
    );
  }
}
