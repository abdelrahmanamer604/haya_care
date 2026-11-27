import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_doctor_notifications_store.dart';
import 'package:haya_care/features/doctor/notifications/domain/repositories/doctor_notifications_repository.dart';
import 'package:haya_care/features/doctor/notifications/presentation/cubit/doctor_notifications_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorNotificationsCubit extends Cubit<DoctorNotificationsState> {
  final DoctorNotificationsRepository _repository;
  final VoidCallback? onChanged;
  S? _lastS;

  DoctorNotificationsCubit(this._repository, {this.onChanged})
      : super(const DoctorNotificationsState()) {
    LocalDoctorNotificationsStore.revision.addListener(_onRevision);
  }

  Future<void> _onRevision() async {
    if (_lastS == null || isClosed) return;
    await _repository.refresh(_lastS!);
    if (!isClosed) {
      _emitState();
      onChanged?.call();
    }
  }

  void _emitState() {
    if (isClosed) return;
    emit(DoctorNotificationsState(
      items: _repository.getNotifications(),
      unreadCount: _repository.unreadCount,
    ));
  }

  Future<void> initIfNeeded(S s) async {
    _lastS = s;
    await _repository.initIfNeeded(s);
    _emitState();
    onChanged?.call();
  }

  Future<void> pushReadingAlert(S s) async {
    _lastS = s;
    await _repository.pushReadingAlert(s);
    await _repository.refresh(s);
    _emitState();
    onChanged?.call();
  }

  Future<void> markRead(int index) async {
    await _repository.markRead(index);
    _emitState();
    onChanged?.call();
  }

  Future<void> markAllRead() async {
    await _repository.markAllRead();
    _emitState();
    onChanged?.call();
  }

  Future<void> clearRead() async {
    await _repository.clearRead();
    _emitState();
    onChanged?.call();
  }

  @override
  Future<void> close() {
    LocalDoctorNotificationsStore.revision.removeListener(_onRevision);
    return super.close();
  }
}
