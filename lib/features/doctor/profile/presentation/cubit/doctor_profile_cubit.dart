import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/core/utils/app_state.dart';
import 'package:haya_care/features/doctor/profile/data/repositories/doctor_profile_repository_impl.dart';
import 'package:haya_care/features/doctor/profile/domain/repositories/doctor_profile_repository.dart';
import 'package:haya_care/features/doctor/profile/presentation/cubit/doctor_profile_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorProfileCubit extends Cubit<DoctorProfileState> {
  final DoctorProfileRepository _repository;
  final ValueChanged<bool>? onAvailabilityChanged;
  final ValueChanged<bool>? onAlertsChanged;
  bool _initialized = false;
  LocalUser? _currentUser;

  DoctorProfileCubit({
    DoctorProfileRepository? repository,
    this.onAvailabilityChanged,
    this.onAlertsChanged,
  })  : _repository = repository ?? DoctorProfileRepositoryImpl(),
        super(const DoctorProfileState());

  Future<void> initIfNeeded(S s) async {
    if (_initialized) return;
    _initialized = true;
    var loaded = _repository.loadProfile(s);
    _currentUser = await LocalAuthStore.getCurrentUser();
    if (_currentUser != null && _currentUser!.role == 'doctor') {
      loaded = loaded.copyWith(
        name: _currentUser!.fullName,
        specialty: _currentUser!.specialty.isNotEmpty
            ? _currentUser!.specialty
            : '—',
        clinic: _currentUser!.hospital.isNotEmpty
            ? _currentUser!.hospital
            : '—',
        experience: _currentUser!.experience.isNotEmpty
            ? _currentUser!.experience
            : '—',
        licenseNumber: _currentUser!.licenseNumber.isNotEmpty
            ? _currentUser!.licenseNumber
            : '—',
        bio: _currentUser!.bio.isNotEmpty ? _currentUser!.bio : '—',
        isAvailable: _currentUser!.isAvailable,
        workSlots: _currentUser!.availabilitySlots,
      );
      _repository.updateProfile(loaded);
    }
    if (!isClosed) emit(DoctorProfileState(profile: loaded));
  }

  Future<void> toggleAvailability(bool value) async {
    final current = state.profile;
    if (current == null) return;
    final updated = current.copyWith(isAvailable: value);
    _repository.updateProfile(updated);
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(isAvailable: value);
      await LocalAuthStore.updateUser(_currentUser!);
    }
    if (!isClosed) emit(DoctorProfileState(profile: updated));
    onAvailabilityChanged?.call(value);
  }

  void toggleAlerts(bool value) {
    final current = state.profile;
    if (current == null) return;
    final updated = current.copyWith(alertsEnabled: value);
    _repository.updateProfile(updated);
    emit(DoctorProfileState(profile: updated));
    onAlertsChanged?.call(value);
  }

  Future<void> saveProfessionalInfo({
    required String specialty,
    required String clinic,
    required String experience,
    required String bio,
  }) async {
    final current = state.profile;
    if (current == null) return;
    final nextSpec =
        specialty.trim().isEmpty ? current.specialty : specialty.trim();
    final nextClinic = clinic.trim().isEmpty ? current.clinic : clinic.trim();
    final nextExp =
        experience.trim().isEmpty ? current.experience : experience.trim();
    final nextBio = bio.trim().isEmpty ? current.bio : bio.trim();
    final updated = current.copyWith(
      specialty: nextSpec,
      clinic: nextClinic,
      experience: nextExp,
      bio: nextBio,
    );
    _repository.updateProfile(updated);
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        specialty: nextSpec == '—' ? '' : nextSpec,
        hospital: nextClinic == '—' ? '' : nextClinic,
        experience: nextExp == '—' ? '' : nextExp,
        bio: nextBio == '—' ? '' : nextBio,
      );
      await LocalAuthStore.updateUser(_currentUser!);
    }
    if (!isClosed) emit(DoctorProfileState(profile: updated));
  }

  Future<void> saveWorkSlots(List<Map<String, String>> slots) async {
    final current = state.profile;
    if (current == null) return;
    final updated = current.copyWith(workSlots: slots);
    _repository.updateProfile(updated);
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(availabilitySlots: slots);
      await LocalAuthStore.updateUser(_currentUser!);
    }
    if (!isClosed) emit(DoctorProfileState(profile: updated));
  }

  void setLanguage(String code) => AppState.setLocale(Locale(code));
  void setThemeMode(ThemeMode mode) => AppState.setThemeMode(mode);
  void setLargeText(bool enabled) => AppState.setLargeTextMode(enabled);
}
