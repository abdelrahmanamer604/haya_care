import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/profile/data/medical_report_pdf_service.dart';
import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_medical_reports_state.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/data/vitals_analytics_calculator.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientMedicalReportsCubit extends Cubit<PatientMedicalReportsState> {
  S? _lastS;

  PatientMedicalReportsCubit() : super(const PatientMedicalReportsState());

  Future<void> initIfNeeded(S s) async {
    _lastS = s;
    await _loadForPeriod(state.selectedPeriod, s);
  }

  Future<void> selectPeriod(int period) async {
    if (state.selectedPeriod == period) return;
    emit(state.copyWith(selectedPeriod: period));
    if (_lastS != null) await _loadForPeriod(period, _lastS!);
  }

  Future<void> _loadForPeriod(int period, S s) async {
    final user = await LocalAuthStore.getCurrentUser();
    final uid = user?.id ?? 'guest';
    final rawVitals = await LocalPatientDataStore.loadVitals(uid);
    final rawMeds = await LocalPatientDataStore.loadMeds(uid);
    final maxDays = switch (period) { 0 => 7, 1 => 30, _ => 90 };
    final readings = VitalsAnalyticsCalculator.fromRawList(rawVitals);
    final metrics = VitalsAnalyticsCalculator.buildMetricsForDays(readings, maxDays);

    String avgOf(VitalCategory cat) =>
        metrics.where((m) => m.category == cat).firstOrNull?.avgValue ?? '—';

    final totalMeds = rawMeds.length;
    final takenMeds = rawMeds.where((m) => m['isTaken'] == true).length;
    final adherence = totalMeds == 0 ? '0%' : '${((takenMeds / totalMeds) * 100).round()}%';

    final (title, range) = switch (period) {
      0 => (s.periodThisWeek, s.periodThisWeek),
      1 => (s.periodThisMonth, s.periodThisMonth),
      _ => (s.periodThreeMonths, s.periodThreeMonths),
    };
    if (isClosed) return;
    emit(state.copyWith(
      summary: ReportPeriodSummary(
        title: title,
        dateRange: range,
        bp: avgOf(VitalCategory.bloodPressure),
        sugar: avgOf(VitalCategory.bloodSugar),
        weight: avgOf(VitalCategory.weight),
        heartRate: avgOf(VitalCategory.heartRate),
        adherence: adherence,
      ),
    ));
  }

  Future<bool> exportPdf(ReportPeriodSummary summary, S s) async {
    emit(state.copyWith(isExporting: true));
    try {
      await MedicalReportPdfService.exportReport(summary, s);
      return true;
    } catch (e, st) {
      debugPrint('PDF Export Error: $e\n$st');
      return false;
    } finally {
      if (!isClosed) emit(state.copyWith(isExporting: false));
    }
  }
}
