import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/data/vitals_analytics_calculator.dart';
import 'package:haya_care/features/patient/vitals/presentation/cubit/patient_analytics_state.dart';

class PatientAnalyticsCubit extends Cubit<PatientAnalyticsState> {
  List<VitalReadingModel> _allReadings = [];
  String _localeName = 'en';

  PatientAnalyticsCubit() : super(const PatientAnalyticsState()) {
    LocalPatientDataStore.revision.addListener(_reload);
    LocalAuthStore.revision.addListener(_reload);
  }

  void _reload() => loadAnalytics();

  void selectPeriod(AnalyticsPeriod period) {
    if (state.selectedPeriod == period) return;
    _emitForPeriod(period);
  }

  Future<void> loadAnalytics({String? localeName}) async {
    if (localeName != null) _localeName = localeName;
    final user = await LocalAuthStore.getCurrentUser();
    final uid = user?.id ?? 'guest';
    final raw = await LocalPatientDataStore.loadVitals(uid);
    final th = await LocalPatientDataStore.loadThresholds(uid);
    _allReadings = VitalsAnalyticsCalculator.fromRawList(
      raw,
      localeName: _localeName,
      bpMax: th['bpMax'] ?? 135,
      sugarMax: th['sugarMax'] ?? 140,
    );
    if (!isClosed) _emitForPeriod(state.selectedPeriod);
  }

  void _emitForPeriod(AnalyticsPeriod period) {
    final metrics = VitalsAnalyticsCalculator.buildMetrics(_allReadings, period);
    final filtered = VitalsAnalyticsCalculator.filterByPeriod(_allReadings, period);
    emit(state.copyWith(
      selectedPeriod: period,
      metrics: metrics,
      recentReadings: filtered.take(5).toList(),
    ));
  }

  @override
  Future<void> close() {
    LocalPatientDataStore.revision.removeListener(_reload);
    LocalAuthStore.revision.removeListener(_reload);
    return super.close();
  }
}
