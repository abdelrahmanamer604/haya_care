import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/patient/vitals/presentation/cubit/patient_analytics_state.dart';

class PatientAnalyticsCubit extends Cubit<PatientAnalyticsState> {
  PatientAnalyticsCubit() : super(const PatientAnalyticsState());

  void selectPeriod(AnalyticsPeriod period) {
    if (state.selectedPeriod == period) return;
    emit(PatientAnalyticsState(selectedPeriod: period));
  }

  Future<void> loadAnalytics() async {
    // TODO: Connect to PatientVitalsRepository
  }
}
