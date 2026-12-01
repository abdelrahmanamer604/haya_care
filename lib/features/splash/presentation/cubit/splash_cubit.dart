import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/routing/routes.dart';

class SplashCubit extends Cubit<String?> {
  Timer? _timer;

  SplashCubit() : super(null);

  void startTimer() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 3), _resolveNextRoute);
  }

  Future<void> _resolveNextRoute() async {
    final user = await LocalAuthStore.getCurrentUser();
    if (isClosed) return;
    if (user != null) {
      emit(user.role == 'doctor' ? Routes.doctorHome : Routes.patientHome);
      return;
    }
    final seen = await LocalAuthStore.hasSeenOnboarding();
    if (isClosed) return;
    emit(seen ? Routes.login : Routes.onboarding);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
