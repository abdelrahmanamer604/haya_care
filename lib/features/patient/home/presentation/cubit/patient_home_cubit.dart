import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/features/patient/home/presentation/cubit/patient_home_state.dart';

class PatientHomeCubit extends Cubit<PatientHomeState> {
  PatientHomeCubit() : super(const PatientHomeInitial()) {
    LocalAuthStore.revision.addListener(_onStoreChanged);
  }

  void _onStoreChanged() {
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    final user = await LocalAuthStore.getCurrentUser();
    if (isClosed) return;
    emit(PatientHomeLoaded(
      userName: user?.fullName ?? '',
      userInitials: user?.initials ?? '',
    ));
  }

  @override
  Future<void> close() {
    LocalAuthStore.revision.removeListener(_onStoreChanged);
    return super.close();
  }
}
