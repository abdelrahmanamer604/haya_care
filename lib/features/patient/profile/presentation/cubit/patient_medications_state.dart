import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';

class PatientMedicationsState {
  final List<MedicationDoseModel> doses;
  final Map<String, bool> takenOverrides;
  final bool initialized;

  const PatientMedicationsState({
    this.doses = const [],
    this.takenOverrides = const {},
    this.initialized = false,
  });

  bool isTaken(MedicationDoseModel dose) =>
      takenOverrides[dose.id] ?? dose.initialTaken;

  PatientMedicationsState copyWith({
    List<MedicationDoseModel>? doses,
    Map<String, bool>? takenOverrides,
    bool? initialized,
  }) {
    return PatientMedicationsState(
      doses: doses ?? this.doses,
      takenOverrides: takenOverrides ?? this.takenOverrides,
      initialized: initialized ?? this.initialized,
    );
  }
}
