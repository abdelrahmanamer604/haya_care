import 'package:haya_care/features/patient/profile/data/models/monitored_patient_model.dart';

class FamilyMemberModel {
  final String id;
  final String initials, name, subtitle;
  final bool isPending;

  const FamilyMemberModel({
    this.id = '',
    required this.initials,
    required this.name,
    required this.subtitle,
    this.isPending = false,
  });
}

class FamilyEmergencyState {
  final bool consentEnabled;
  final bool isEditingInfo;
  final String secretToken;
  final String contactName;
  final String relationship;
  final String phone;
  final String allergy;
  final String patientName;
  final String avatarPath;
  final String bloodType;
  final String conditionsText;
  final String medicationsText;
  final List<FamilyMemberModel> members;
  final List<MonitoredPatientModel> monitoredPeople;
  final bool initialized;

  const FamilyEmergencyState({
    this.consentEnabled = false,
    this.isEditingInfo = false,
    this.secretToken = 'HC-9482',
    this.contactName = '',
    this.relationship = '',
    this.phone = '',
    this.allergy = '',
    this.patientName = '',
    this.avatarPath = '',
    this.bloodType = '—',
    this.conditionsText = '',
    this.medicationsText = '',
    this.members = const [],
    this.monitoredPeople = const [],
    this.initialized = false,
  });

  FamilyEmergencyState copyWith({
    bool? consentEnabled,
    bool? isEditingInfo,
    String? secretToken,
    String? contactName,
    String? relationship,
    String? phone,
    String? allergy,
    String? patientName,
    String? avatarPath,
    String? bloodType,
    String? conditionsText,
    String? medicationsText,
    List<FamilyMemberModel>? members,
    List<MonitoredPatientModel>? monitoredPeople,
    bool? initialized,
  }) {
    return FamilyEmergencyState(
      consentEnabled: consentEnabled ?? this.consentEnabled,
      isEditingInfo: isEditingInfo ?? this.isEditingInfo,
      secretToken: secretToken ?? this.secretToken,
      contactName: contactName ?? this.contactName,
      relationship: relationship ?? this.relationship,
      phone: phone ?? this.phone,
      allergy: allergy ?? this.allergy,
      patientName: patientName ?? this.patientName,
      avatarPath: avatarPath ?? this.avatarPath,
      bloodType: bloodType ?? this.bloodType,
      conditionsText: conditionsText ?? this.conditionsText,
      medicationsText: medicationsText ?? this.medicationsText,
      members: members ?? this.members,
      monitoredPeople: monitoredPeople ?? this.monitoredPeople,
      initialized: initialized ?? this.initialized,
    );
  }
}
