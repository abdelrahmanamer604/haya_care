import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_health_tips_store.dart';
import 'package:haya_care/features/patient/profile/data/profile_demo_data.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_health_tips_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientHealthTipsCubit extends Cubit<PatientHealthTipsState> {
  S? _lastS;

  PatientHealthTipsCubit() : super(const PatientHealthTipsState()) {
    LocalHealthTipsStore.revision.addListener(_onRevision);
  }

  void _onRevision() {
    final s = _lastS;
    if (!isClosed && s != null) loadTips(s);
  }

  Future<void> loadTips(S s) async {
    _lastS = s;
    emit(state.copyWith(isLoading: true));
    final tips = await LocalHealthTipsStore.loadTips(s);
    if (isClosed) return;
    emit(state.copyWith(tips: tips, isLoading: false));
  }

  void selectFilter(int filter) => emit(state.copyWith(selectedFilter: filter));

  List<HealthTipModel> filterTips(List<HealthTipModel> all) {
    if (state.selectedFilter == 0) return all;
    return all.where((t) => t.categoryId == state.selectedFilter).toList();
  }

  @override
  Future<void> close() {
    LocalHealthTipsStore.revision.removeListener(_onRevision);
    return super.close();
  }
}
