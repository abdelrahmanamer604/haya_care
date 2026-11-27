import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_health_tips_state.dart';

class PatientHealthTipsCubit extends Cubit<PatientHealthTipsState> {
  PatientHealthTipsCubit() : super(const PatientHealthTipsState());

  void selectFilter(int filter) {
    if (state.selectedFilter == filter) return;
    emit(state.copyWith(selectedFilter: filter));
  }

  List<HealthTipModel> filterTips(List<HealthTipModel> all) {
    if (state.selectedFilter == 0) return all;
    return all.where((t) => t.categoryId == state.selectedFilter).toList();
  }
}
