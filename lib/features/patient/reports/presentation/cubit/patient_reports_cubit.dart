import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/patient/reports/presentation/cubit/patient_reports_state.dart';

class PatientReportsCubit extends Cubit<PatientReportsState> {
  PatientReportsCubit() : super(const PatientReportsInitial());

  Future<void> loadReports() async {
    emit(const PatientReportsLoading());
    // TODO: Connect to PatientReportsRepository
    emit(const PatientReportsLoaded());
  }
}
