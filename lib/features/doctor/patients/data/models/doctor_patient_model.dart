enum DoctorPatientFilter { all, needsFollowUp, stable }

enum DoctorPatientPriority { high, medium, normal, restricted }

class DoctorPatientReading {
  final String label;
  final String value;
  final String unit;
  final String timeAgo;
  final bool isAbnormal;

  const DoctorPatientReading({
    required this.label,
    required this.value,
    required this.unit,
    required this.timeAgo,
    this.isAbnormal = false,
  });
}

class DoctorPrescriptionItem {
  final String medication;
  final String instructions;
  final String prescribedBy;
  final String dateLabel;

  const DoctorPrescriptionItem({
    required this.medication,
    required this.instructions,
    required this.prescribedBy,
    required this.dateLabel,
  });
}

class DoctorPatientModel {
  final String id;
  final String initials;
  final String name;
  final String summary;
  final String statusHint;
  final DoctorPatientPriority priority;
  final bool hasConsented;
  final bool isCareActive;
  final int bpMaxThreshold;
  final int sugarMaxThreshold;
  final String thresholdSetBy;
  final List<DoctorPatientReading> readings;
  final List<DoctorPrescriptionItem> prescriptions;
  final List<String> privateNotes;

  const DoctorPatientModel({
    required this.id,
    required this.initials,
    required this.name,
    required this.summary,
    required this.statusHint,
    required this.priority,
    required this.hasConsented,
    this.isCareActive = true,
    this.bpMaxThreshold = 135,
    this.sugarMaxThreshold = 140,
    required this.thresholdSetBy,
    this.readings = const [],
    this.prescriptions = const [],
    this.privateNotes = const [],
  });

  DoctorPatientModel copyWith({
    bool? isCareActive,
    int? bpMaxThreshold,
    int? sugarMaxThreshold,
    List<DoctorPrescriptionItem>? prescriptions,
    List<String>? privateNotes,
  }) =>
      DoctorPatientModel(
        id: id,
        initials: initials,
        name: name,
        summary: summary,
        statusHint: statusHint,
        priority: priority,
        hasConsented: hasConsented,
        isCareActive: isCareActive ?? this.isCareActive,
        bpMaxThreshold: bpMaxThreshold ?? this.bpMaxThreshold,
        sugarMaxThreshold: sugarMaxThreshold ?? this.sugarMaxThreshold,
        thresholdSetBy: thresholdSetBy,
        readings: readings,
        prescriptions: prescriptions ?? this.prescriptions,
        privateNotes: privateNotes ?? this.privateNotes,
      );
}
