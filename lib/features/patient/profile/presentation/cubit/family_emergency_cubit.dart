import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/patient/profile/data/models/monitored_patient_model.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/family_emergency_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class FamilyEmergencyCubit extends Cubit<FamilyEmergencyState> {
  FamilyEmergencyCubit() : super(const FamilyEmergencyState());

  void initIfNeeded(S s) {
    if (state.initialized) return;
    emit(state.copyWith(
      contactName: s.emergencyContactName,
      relationship: s.emergencyContactRelation,
      phone: s.emergencyContactPhone,
      allergy: s.allergyShortValue,
      members: [
        FamilyMemberModel(
          initials: s.emergencyMemberInitials,
          name: s.emergencyContactName,
          subtitle: s.primaryContactSubtitle,
        ),
      ],
      monitoredPeople: getMonitoredPatientsDemo(s),
      initialized: true,
    ));
  }

  void setConsent(bool value) => emit(state.copyWith(consentEnabled: value));

  void regenerateSecretLink() {
    final code = (1000 + DateTime.now().millisecond * 9) % 9000 + 1000;
    emit(state.copyWith(secretToken: 'HC-$code'));
  }

  void startEditing() => emit(state.copyWith(isEditingInfo: true));

  void cancelEditing() => emit(state.copyWith(isEditingInfo: false));

  void saveEmergencyInfo({
    required String name,
    required String relation,
    required String phoneNumber,
    required String allergyText,
  }) {
    emit(state.copyWith(
      contactName: name.trim().isNotEmpty ? name.trim() : state.contactName,
      relationship: relation.trim().isNotEmpty ? relation.trim() : state.relationship,
      phone: phoneNumber.trim().isNotEmpty ? phoneNumber.trim() : state.phone,
      allergy: allergyText.trim().isNotEmpty ? allergyText.trim() : state.allergy,
      isEditingInfo: false,
    ));
  }

  void addFamilyMember({
    required String name,
    required String relation,
    required String email,
    required S s,
  }) {
    final trimmed = name.trim();
    final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'
        : (trimmed.length >= 2 ? trimmed.substring(0, 2) : trimmed);
    final updated = List<FamilyMemberModel>.from(state.members)
      ..add(FamilyMemberModel(
        initials: initials.toUpperCase(),
        name: trimmed,
        subtitle: '${relation.trim()} · ${email.trim()}',
        isPending: true,
      ));
    emit(state.copyWith(members: updated));
  }

  void removeFamilyMember(int index) {
    if (index < 0 || index >= state.members.length) return;
    final updated = List<FamilyMemberModel>.from(state.members)..removeAt(index);
    emit(state.copyWith(members: updated));
  }

  void acceptMonitoredInvite(int index) {
    if (index < 0 || index >= state.monitoredPeople.length) return;
    final updated = List<MonitoredPatientModel>.from(state.monitoredPeople);
    updated[index] = updated[index].copyWith(isPending: false);
    emit(state.copyWith(monitoredPeople: updated));
  }

  void removeMonitoredPerson(int index) {
    if (index < 0 || index >= state.monitoredPeople.length) return;
    final updated = List<MonitoredPatientModel>.from(state.monitoredPeople)..removeAt(index);
    emit(state.copyWith(monitoredPeople: updated));
  }
}
