import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/patient/home/presentation/cubit/home_sos_state.dart';

class HomeSosCubit extends Cubit<HomeSosState> {
  Timer? _timer;

  HomeSosCubit() : super(const HomeSosState());

  void triggerSos() {
    if (state.isCoolingDown) return;
    emit(const HomeSosState(cooldownSeconds: 120));
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.cooldownSeconds <= 1) {
        timer.cancel();
        emit(const HomeSosState(cooldownSeconds: 0));
      } else {
        emit(HomeSosState(cooldownSeconds: state.cooldownSeconds - 1));
      }
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
