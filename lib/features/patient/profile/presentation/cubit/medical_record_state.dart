enum MedicalRecordCategory { conditions, allergies, medications }

class MedicalRecordState {
  final List<String> conditions;
  final List<String> allergies;
  final List<String> medications;
  final String emergencyName;
  final String emergencyRelation;
  final String emergencyPhone;
  final bool initialized;

  const MedicalRecordState({
    this.conditions = const [],
    this.allergies = const [],
    this.medications = const [],
    this.emergencyName = '',
    this.emergencyRelation = '',
    this.emergencyPhone = '',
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
    String? emergencyName,
    String? emergencyRelation,
    String? emergencyPhone,
    bool? initialized,
  }) {
    return MedicalRecordState(
      conditions: conditions ?? this.conditions,
      allergies: allergies ?? this.allergies,
      medications: medications ?? this.medications,
      emergencyName: emergencyName ?? this.emergencyName,
      emergencyRelation: emergencyRelation ?? this.emergencyRelation,
      emergencyPhone: emergencyPhone ?? this.emergencyPhone,
      initialized: initialized ?? this.initialized,
    );
  }
}
