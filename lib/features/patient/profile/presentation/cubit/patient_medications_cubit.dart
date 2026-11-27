import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_medications_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientMedicationsCubit extends Cubit<PatientMedicationsState> {
  String _uid = 'guest';
  S? _lastS;

  PatientMedicationsCubit() : super(const PatientMedicationsState()) {
    LocalPatientDataStore.revision.addListener(_reload);
  }

  void _reload() {
    if (_lastS != null) _loadMeds(_lastS!);
  }

  Future<void> initIfNeeded(S s) async {
    _lastS = s;
    if (state.initialized) return;
    await _loadMeds(s);
  }

  Future<void> _loadMeds(S s) async {
    final user = await LocalAuthStore.getCurrentUser();
    _uid = user?.id ?? 'guest';
    final raw = await LocalPatientDataStore.loadMeds(_uid);
    final doses = <MedicationDoseModel>[];
    final overrides = <String, bool>{};
    for (final m in raw) {
      final id = m['id'] as String? ?? '';
      final taken = m['isTaken'] as bool? ?? false;
      doses.add(MedicationDoseModel(
        id: id,
        name: m['name'] as String? ?? '',
        dosage: m['dosage'] as String? ?? '',
        schedule: m['schedule'] as String? ?? '',
        initialTaken: taken,
      ));
      overrides[id] = taken;
    }
    if (!isClosed) {
      emit(state.copyWith(
        doses: doses,
        takenOverrides: overrides,
        initialized: true,
      ));
    }
  }

  Future<void> _persist(
    List<MedicationDoseModel> doses,
    Map<String, bool> overrides,
  ) async {
    await LocalPatientDataStore.saveMeds(
      _uid,
      doses
          .map((d) => {
                'id': d.id,
                'name': d.name,
                'dosage': d.dosage,
                'schedule': d.schedule,
                'isTaken': overrides[d.id] ?? d.initialTaken,
              })
          .toList(),
    );
  }

  bool isTaken(MedicationDoseModel dose) => state.isTaken(dose);

  void toggleDose(MedicationDoseModel dose) {
    final updated = Map<String, bool>.from(state.takenOverrides);
    updated[dose.id] = !state.isTaken(dose);
    emit(state.copyWith(takenOverrides: updated));
    _persist(state.doses, updated);
  }

  void addMedication({
    required String name,
    required String dosage,
    required String frequency,
    required String schedule,
  }) {
    final id = 'med_${DateTime.now().millisecondsSinceEpoch}';
    final updated = List<MedicationDoseModel>.from(state.doses)
      ..insert(
        0,
        MedicationDoseModel(
          id: id,
          name: name.trim(),
          dosage: '$dosage · $frequency',
          schedule: schedule,
          initialTaken: false,
        ),
      );
    emit(state.copyWith(doses: updated));
    _persist(updated, state.takenOverrides);
  }

  void updateMedication({
    required String id,
    required String name,
    required String dosage,
    required String frequency,
    required String schedule,
  }) {
    final index = state.doses.indexWhere((d) => d.id == id);
    if (index == -1) return;
    final updated = List<MedicationDoseModel>.from(state.doses);
    updated[index] = MedicationDoseModel(
      id: id,
      name: name.trim(),
      dosage: '$dosage · $frequency',
      schedule: schedule,
      initialTaken: updated[index].initialTaken,
    );
    emit(state.copyWith(doses: updated));
    _persist(updated, state.takenOverrides);
  }

  void deleteMedication(String id) {
    final updatedDoses = List<MedicationDoseModel>.from(state.doses)
      ..removeWhere((d) => d.id == id);
    final updatedOverrides = Map<String, bool>.from(state.takenOverrides)
      ..remove(id);
    emit(state.copyWith(doses: updatedDoses, takenOverrides: updatedOverrides));
    _persist(updatedDoses, updatedOverrides);
  }

  @override
  Future<void> close() {
    LocalPatientDataStore.revision.removeListener(_reload);
    return super.close();
  }
}
