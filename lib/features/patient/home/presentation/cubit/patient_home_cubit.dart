import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/home/presentation/cubit/patient_home_state.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';

class PatientHomeCubit extends Cubit<PatientHomeState> {
  PatientHomeCubit() : super(const PatientHomeInitial()) {
    LocalAuthStore.revision.addListener(_onStoreChanged);
    LocalPatientDataStore.revision.addListener(_onStoreChanged);
  }

  void _onStoreChanged() => loadHomeData();

  Future<void> loadHomeData() async {
    final user = await LocalAuthStore.getCurrentUser();
    final uid = user?.id ?? 'guest';
    final raw = await LocalPatientDataStore.loadVitals(uid);
    final latest = <VitalCategory, VitalReadingModel>{};
    for (final j in raw) {
      final cat = VitalCategory.values.firstWhere(
        (c) => c.name == j['category'],
        orElse: () => VitalCategory.bloodPressure,
      );
      if (latest.containsKey(cat)) continue;
      latest[cat] = VitalReadingModel(
        id: j['id'] as String? ?? '',
        category: cat,
        value: j['value'] as String? ?? '',
        unit: j['unit'] as String? ?? '',
        timeLabel: j['timeLabel'] as String? ?? '',
        note: j['note'] as String? ?? '',
        status: VitalStatus.normal,
        daysAgo: j['daysAgo'] as int? ?? 0,
      );
    }
    if (isClosed) return;
    emit(PatientHomeLoaded(
      userName: user?.fullName ?? '',
      userInitials: user?.initials ?? '',
      latestByCategory: latest,
    ));
  }

  @override
  Future<void> close() {
    LocalAuthStore.revision.removeListener(_onStoreChanged);
    LocalPatientDataStore.revision.removeListener(_onStoreChanged);
    return super.close();
  }
}
