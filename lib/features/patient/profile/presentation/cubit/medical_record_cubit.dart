import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/medical_record_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class MedicalRecordCubit extends Cubit<MedicalRecordState> {
  String _uid = 'guest';

  MedicalRecordCubit() : super(const MedicalRecordState()) {
    LocalPatientDataStore.revision.addListener(_reloadEmergency);
  }

  Future<void> _reloadEmergency() async {
    if (!state.initialized) return;
    final info = await LocalPatientDataStore.loadEmergencyInfo(_uid);
    if (isClosed) return;
    emit(state.copyWith(
      emergencyName: info['name'] as String? ?? '',
      emergencyRelation: info['relation'] as String? ?? '',
      emergencyPhone: info['phone'] as String? ?? '',
    ));
  }

  Future<void> initIfNeeded(S s) async {
    if (state.initialized) return;
    final user = await LocalAuthStore.getCurrentUser();
    _uid = user?.id ?? 'guest';
    final conds = await LocalPatientDataStore.loadRecordCategory(_uid, 'conditions');
    final allergies = await LocalPatientDataStore.loadRecordCategory(_uid, 'allergies');
    final meds = await LocalPatientDataStore.loadRecordCategory(_uid, 'medications');
    final info = await LocalPatientDataStore.loadEmergencyInfo(_uid);
    if (isClosed) return;
    emit(state.copyWith(
      conditions: conds,
      allergies: allergies,
      medications: meds,
      emergencyName: info['name'] as String? ?? '',
      emergencyRelation: info['relation'] as String? ?? '',
      emergencyPhone: info['phone'] as String? ?? '',
      initialized: true,
    ));
  }

  List<String> itemsFor(MedicalRecordCategory category) => state.itemsFor(category);

  void addItem(MedicalRecordCategory category, String rawValue) {
    final value = rawValue.trim();
    if (value.isEmpty) return;
    final updated = List<String>.from(state.itemsFor(category))..add(value);
    _emitForCategory(category, updated);
  }

  void removeItem(MedicalRecordCategory category, int index) {
    final current = state.itemsFor(category);
    if (index < 0 || index >= current.length) return;
    final updated = List<String>.from(current)..removeAt(index);
    _emitForCategory(category, updated);
  }

  void _emitForCategory(MedicalRecordCategory category, List<String> updated) {
    LocalPatientDataStore.saveRecordCategory(_uid, category.name, updated);
    switch (category) {
      case MedicalRecordCategory.conditions:
        emit(state.copyWith(conditions: updated));
      case MedicalRecordCategory.allergies:
        emit(state.copyWith(allergies: updated));
      case MedicalRecordCategory.medications:
        emit(state.copyWith(medications: updated));
    }
  }

  @override
  Future<void> close() {
    LocalPatientDataStore.revision.removeListener(_reloadEmergency);
    return super.close();
  }
}
