import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_family_bridge.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/profile/data/models/monitored_patient_model.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/family_emergency_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class FamilyEmergencyCubit extends Cubit<FamilyEmergencyState> {
  String _uid = 'guest';
  S? _lastS;

  FamilyEmergencyCubit() : super(const FamilyEmergencyState()) {
    LocalCareBridge.revision.addListener(_reload);
    LocalAuthStore.revision.addListener(_reload);
  }

  void _reload() {
    if (_lastS != null) _loadFromStore(_lastS!);
  }

  Future<void> initIfNeeded(S s) async {
    _lastS = s;
    if (state.initialized) return;
    await _loadFromStore(s);
  }

  Future<void> _loadFromStore(S s) async {
    final user = await LocalAuthStore.getCurrentUser();
    _uid = user?.id ?? 'guest';
    final info = await LocalPatientDataStore.loadEmergencyInfo(_uid);
    final links = await LocalFamilyBridge.getAllLinks();
    final conds = await LocalPatientDataStore.loadRecordCategory(_uid, 'conditions');
    final recAllergies = await LocalPatientDataStore.loadRecordCategory(_uid, 'allergies');
    final meds = await LocalPatientDataStore.loadMeds(_uid);
    final recMeds = await LocalPatientDataStore.loadRecordCategory(_uid, 'medications');
    final medNames = {
      ...meds.map((m) => m['name'] as String? ?? '').where((e) => e.isNotEmpty),
      ...recMeds,
    }.toList();

    final members = links.where((l) => l.patientId == _uid).map((l) => FamilyMemberModel(
          id: l.id,
          initials: _initials(l.memberName),
          name: l.memberName,
          subtitle: '${l.relation} · ${l.memberEmail}',
          isPending: l.status == 'pending',
        )).toList();

    final monitored = <MonitoredPatientModel>[];
    for (final l in links.where((l) => l.memberId == _uid)) {
      final rawVitals = l.status == 'accepted' ? await LocalPatientDataStore.loadVitals(l.patientId) : <Map<String, dynamic>>[];
      final vitals = rawVitals.take(4).map((v) => MonitoredVitalSummary(
            label: v['category'] as String? ?? s.bloodPressure,
            value: v['value'] as String? ?? '',
            unit: v['unit'] as String? ?? '',
          )).toList();
      monitored.add(MonitoredPatientModel(
        id: l.id,
        initials: _initials(l.patientName),
        name: l.patientName,
        relation: s.readOnlyBadge,
        isPending: l.status == 'pending',
        vitals: vitals,
      ));
    }

    final savedAllergy = info['allergy'] as String? ?? '';
    final allergyDisplay = savedAllergy.isNotEmpty && savedAllergy != '—'
        ? savedAllergy
        : (recAllergies.isNotEmpty ? recAllergies.join(', ') : '—');
    if (isClosed) return;
    emit(state.copyWith(
      consentEnabled: info['consent'] as bool? ?? false,
      secretToken: info['token'] as String? ?? 'HC-9482',
      contactName: info['name'] as String? ?? '—',
      relationship: info['relation'] as String? ?? '—',
      phone: info['phone'] as String? ?? '—',
      allergy: allergyDisplay,
      patientName: user?.fullName.isNotEmpty == true ? user!.fullName : '—',
      avatarPath: user?.avatarPath ?? '',
      bloodType: (info['bloodType'] as String?)?.isNotEmpty == true ? info['bloodType'] as String : '—',
      conditionsText: conds.isNotEmpty ? conds.join(', ') : '—',
      medicationsText: medNames.isNotEmpty ? medNames.join(', ') : '—',
      members: members,
      monitoredPeople: monitored,
      initialized: true,
    ));
  }

  String shareableSummary(S s) =>
      '${state.patientName}\n${s.conditionsShortLabel}: ${state.conditionsText}\n${s.allergiesTitle}: ${state.allergy}\n${s.medicationsShortLabel}: ${state.medicationsText}\n${s.emergencyShortLabel}: ${state.contactName} (${state.phone})\nQR: ${state.secretToken}';

  Future<void> _saveInfo({bool? consent, String? token, String? name, String? rel, String? phone, String? allergy, String? bloodType}) async {
    await LocalPatientDataStore.saveEmergencyInfo(_uid, {
      'consent': consent ?? state.consentEnabled,
      'token': token ?? state.secretToken,
      'name': name ?? state.contactName,
      'relation': rel ?? state.relationship,
      'phone': phone ?? state.phone,
      'allergy': allergy ?? state.allergy,
      'bloodType': bloodType ?? state.bloodType,
    });
  }

  Future<void> setConsent(bool value) async {
    emit(state.copyWith(consentEnabled: value));
    await _saveInfo(consent: value);
  }

  Future<void> regenerateSecretLink() async {
    final token = 'HC-${(1000 + DateTime.now().millisecond * 9) % 9000 + 1000}';
    emit(state.copyWith(secretToken: token));
    await _saveInfo(token: token);
  }

  void startEditing() => emit(state.copyWith(isEditingInfo: true));
  void cancelEditing() => emit(state.copyWith(isEditingInfo: false));

  Future<void> saveBloodType(String bloodType) async {
    final b = bloodType.trim().isNotEmpty ? bloodType.trim().toUpperCase() : '—';
    emit(state.copyWith(bloodType: b));
    await _saveInfo(bloodType: b);
  }

  Future<void> saveEmergencyInfo({required String name, required String relation, required String phoneNumber}) async {
    final n = name.trim().isNotEmpty ? name.trim() : state.contactName;
    final r = relation.trim().isNotEmpty ? relation.trim() : state.relationship;
    final p = phoneNumber.trim().isNotEmpty ? phoneNumber.trim() : state.phone;
    emit(state.copyWith(contactName: n, relationship: r, phone: p, isEditingInfo: false));
    await _saveInfo(name: n, rel: r, phone: p);
  }

  Future<bool> addFamilyMember({required String name, required String relation, required String email, required S s}) async {
    final patient = await LocalAuthStore.getCurrentUser();
    if (patient == null) return false;
    final targetEmail = email.trim().toLowerCase();
    final users = await LocalAuthStore.getAllUsers();
    final member = users.where((u) => u.email.toLowerCase() == targetEmail && u.id != patient.id).firstOrNull;
    if (member == null) return false;
    await LocalFamilyBridge.sendInvite(patient: patient, member: member, relation: relation);
    await _loadFromStore(s);
    return true;
  }

  Future<void> removeFamilyMember(int index) async {
    if (index < 0 || index >= state.members.length) return;
    await LocalFamilyBridge.removeLink(state.members[index].id);
  }

  Future<void> acceptMonitoredInvite(int index) async {
    if (index < 0 || index >= state.monitoredPeople.length) return;
    await LocalFamilyBridge.acceptInvite(state.monitoredPeople[index].id);
  }

  Future<void> removeMonitoredPerson(int index) async {
    if (index < 0 || index >= state.monitoredPeople.length) return;
    await LocalFamilyBridge.removeLink(state.monitoredPeople[index].id);
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts.isNotEmpty ? parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase() : 'HC';
  }

  @override
  Future<void> close() {
    LocalCareBridge.revision.removeListener(_reload);
    LocalAuthStore.revision.removeListener(_reload);
    return super.close();
  }
}
