enum MedicalRecordCategory { conditions, allergies, medications }

class MedicalRecordState {
  final List<String> conditions;
  final List<String> allergies;
  final List<String> medications;
  final bool initialized;

  const MedicalRecordState({
    this.conditions = const [],
    this.allergies = const [],
    this.medications = const [],
    this.initialized = false,
  });

  List<String> itemsFor(MedicalRecordCategory category) {
    switch (category) {
      case MedicalRecordCategory.conditions:
        return conditions;
      case MedicalRecordCategory.allergies:
        return allergies;
      case MedicalRecordCategory.medications:
        return medications;
    }
  }

  MedicalRecordState copyWith({
    List<String>? conditions,
    List<String>? allergies,
    List<String>? medications,
    bool? initialized,
  }) {
    return MedicalRecordState(
      conditions: conditions ?? this.conditions,
      allergies: allergies ?? this.allergies,
      medications: medications ?? this.medications,
      initialized: initialized ?? this.initialized,
    );
  }
}
