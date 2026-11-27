import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/doctor/notifications/domain/repositories/doctor_notifications_repository.dart';
import 'package:haya_care/features/doctor/notifications/presentation/cubit/doctor_notifications_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorNotificationsCubit extends Cubit<DoctorNotificationsState> {
  final DoctorNotificationsRepository _repository;
  final VoidCallback? onChanged;

  DoctorNotificationsCubit(this._repository, {this.onChanged})
      : super(const DoctorNotificationsState());

  void _emitState() {
    emit(DoctorNotificationsState(items: _repository.getNotifications(), unreadCount: _repository.unreadCount));
  }

  void initIfNeeded(S s) {
    _repository.initIfNeeded(s);
    _emitState();
  }

  void pushReadingAlert(S s) {
    _repository.pushReadingAlert(s);
    _emitState();
    onChanged?.call();
  }

  void markRead(int index) {
    _repository.markRead(index);
    _emitState();
    onChanged?.call();
  }

  void markAllRead() {
    _repository.markAllRead();
    _emitState();
    onChanged?.call();
  }

  void clearRead() {
    _repository.clearRead();
    _emitState();
    onChanged?.call();
  }
}
