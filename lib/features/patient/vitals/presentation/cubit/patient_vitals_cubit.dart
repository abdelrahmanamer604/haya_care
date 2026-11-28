import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/core/utils/app_state.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/data/vital_status_evaluator.dart';
import 'package:haya_care/features/patient/vitals/presentation/cubit/patient_vitals_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class PatientVitalsCubit extends Cubit<PatientVitalsState> {
  final List<VitalReadingModel> _readings = [];
  String _uid = 'guest';
  bool _loaded = false;
  int _bpMax = 135;
  int _sugarMax = 140;

  PatientVitalsCubit() : super(const PatientVitalsState()) {
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    final user = await LocalAuthStore.getCurrentUser();
    _uid = user?.id ?? 'guest';
    final raw = await LocalPatientDataStore.loadVitals(_uid);
    final th = await LocalPatientDataStore.loadThresholds(_uid);
    _bpMax = th['bpMax'] ?? 135;
    _sugarMax = th['sugarMax'] ?? 140;
    _readings
      ..clear()
      ..addAll(raw.map(_fromJson));
    _loaded = true;
    if (!isClosed) _emitUpdated();
  }

  Future<void> _persist() async {
    if (!_loaded) {
      final user = await LocalAuthStore.getCurrentUser();
      _uid = user?.id ?? 'guest';
      _loaded = true;
    }
    await LocalPatientDataStore.saveVitals(
      _uid,
      _readings.map(_toJson).toList(),
    );
  }

  void _emitUpdated({VitalCategory? cat, VitalDateFilter? filter}) {
    emit(PatientVitalsState(
      selectedCategory: cat ?? state.selectedCategory,
      selectedFilter: filter ?? state.selectedFilter,
      version: state.version + 1,
    ));
  }

  void selectCategory(VitalCategory category) {
    if (state.selectedCategory == category) return;
    _emitUpdated(cat: category);
  }

  void selectFilter(VitalDateFilter filter) {
    if (state.selectedFilter == filter) return;
    _emitUpdated(filter: filter);
  }

  void addReading({required S s, required String value, required String note, DateTime? measuredAt}) {
    final cat = state.selectedCategory;
    final recorded = DateTime.now();
    final measured = measuredAt ?? recorded;
    final outerTime = DateFormat('h:mm a · d MMM', s.localeName).format(recorded);
    final measuredTime = DateFormat('h:mm a', s.localeName).format(measured);
    final baseNote = (cat == VitalCategory.bloodSugar && AppState.ramadanMode.value)
        ? (note.trim().isEmpty ? s.fastingTag : '${s.fastingTag} · ${note.trim()}')
        : note.trim();
    final resolvedNote = baseNote.isEmpty ? measuredTime : '$measuredTime · $baseNote';
    _readings.insert(
      0,
      VitalReadingModel(
        id: recorded.millisecondsSinceEpoch.toString(),
        category: cat,
        value: value,
        unit: _unitForCategory(s, cat),
        timeLabel: outerTime,
        note: resolvedNote,
        status: VitalStatusEvaluator.evaluate(category: cat, value: value, bpMax: _bpMax, sugarMax: _sugarMax),
        daysAgo: recorded.difference(measured).inDays.clamp(0, 3650),
      ),
    );
    _emitUpdated();
    _persist();
  }

  void updateReading({
    required VitalReadingModel original,
    required String value,
    required String note,
    DateTime? measuredAt,
  }) {
    final idx = _readings.indexWhere((r) => r.id == original.id);
    if (idx == -1) return;
    final days = measuredAt != null ? DateTime.now().difference(measuredAt).inDays.clamp(0, 3650) : original.daysAgo;
    _readings[idx] = VitalReadingModel(
      id: original.id,
      category: original.category,
      value: value,
      unit: original.unit,
      timeLabel: original.timeLabel,
      note: note,
      status: VitalStatusEvaluator.evaluate(category: original.category, value: value, bpMax: _bpMax, sugarMax: _sugarMax),
      daysAgo: days,
    );
    _emitUpdated();
    _persist();
  }

  void deleteReading(String id) {
    _readings.removeWhere((r) => r.id == id);
    _emitUpdated();
    _persist();
  }

  List<VitalReadingModel> filteredReadings(S s) {
    final all = _readings.where((r) => r.category == state.selectedCategory).map((r) {
      final ms = int.tryParse(r.id);
      final label = ms != null ? DateFormat('h:mm a · d MMM', s.localeName).format(DateTime.fromMillisecondsSinceEpoch(ms)) : r.timeLabel;
      return VitalReadingModel(id: r.id, category: r.category, value: r.value, unit: _unitForCategory(s, r.category), timeLabel: label, note: r.note, status: r.status, daysAgo: r.daysAgo);
    }).toList();
    return switch (state.selectedFilter) {
      VitalDateFilter.last7Days => all.where((r) => r.daysAgo <= 7).toList(),
      VitalDateFilter.last30Days => all.where((r) => r.daysAgo <= 30).toList(),
      VitalDateFilter.all => all,
    };
  }

  Map<String, dynamic> _toJson(VitalReadingModel r) => {
        'id': r.id,
        'category': r.category.name,
        'value': r.value,
        'unit': r.unit,
        'timeLabel': r.timeLabel,
        'note': r.note,
        'status': r.status.name,
        'daysAgo': r.daysAgo,
        'timestampIso': DateTime.now().subtract(Duration(days: r.daysAgo)).toIso8601String(),
      };

  VitalReadingModel _fromJson(Map<String, dynamic> j) {
    final ts = DateTime.tryParse(j['timestampIso'] as String? ?? '');
    final computedDays = ts != null ? DateTime.now().difference(ts).inDays : (j['daysAgo'] as int? ?? 0);
    final cat = VitalCategory.values.firstWhere((c) => c.name == j['category'], orElse: () => VitalCategory.bloodPressure);
    final val = j['value'] as String? ?? '';
    return VitalReadingModel(
      id: j['id'] as String? ?? '',
      category: cat,
      value: val,
      unit: j['unit'] as String? ?? '',
      timeLabel: j['timeLabel'] as String? ?? '',
      note: j['note'] as String? ?? '',
      status: VitalStatusEvaluator.evaluate(category: cat, value: val, bpMax: _bpMax, sugarMax: _sugarMax),
      daysAgo: computedDays,
    );
  }

  String _unitForCategory(S s, VitalCategory category) => switch (category) {
        VitalCategory.bloodPressure => s.bloodPressureUnit,
        VitalCategory.bloodSugar => s.bloodSugarUnit,
        VitalCategory.weight => s.weightUnit,
        VitalCategory.heartRate => s.heartRateUnit,
        VitalCategory.oxygen => s.oxygenUnit,
        VitalCategory.temperature => s.temperatureUnit,
      };
}
