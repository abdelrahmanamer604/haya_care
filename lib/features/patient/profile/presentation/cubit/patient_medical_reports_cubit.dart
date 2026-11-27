import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/patient/profile/data/medical_report_pdf_service.dart';
import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_medical_reports_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientMedicalReportsCubit extends Cubit<PatientMedicalReportsState> {
  PatientMedicalReportsCubit() : super(const PatientMedicalReportsState());

  void selectPeriod(int period) {
    if (state.selectedPeriod == period) return;
    emit(state.copyWith(selectedPeriod: period));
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
      emit(state.copyWith(isExporting: false));
    }
  }
}
