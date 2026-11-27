import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_profile_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientProfileCubit extends Cubit<PatientProfileState> {
  LocalUser? _currentUser;

  PatientProfileCubit() : super(const PatientProfileState());

  Future<void> initIfNeeded(S s) async {
    if (state.initialized) return;
    _currentUser = await LocalAuthStore.getCurrentUser();
    final name = _currentUser?.fullName.isNotEmpty == true
        ? _currentUser!.fullName
        : s.profileDemoName;
    final email = _currentUser?.email.isNotEmpty == true
        ? _currentUser!.email
        : s.profileDemoEmail;
    final initials = _currentUser != null ? _currentUser!.initials : s.profileDemoInitials;
    if (isClosed) return;
    emit(state.copyWith(
      userName: name,
      userEmail: email,
      userInitials: initials,
      initialized: true,
    ));
  }

  void startEditingPersonalInfo() => emit(state.copyWith(isEditingPersonalInfo: true));

  void cancelEditingPersonalInfo() => emit(state.copyWith(isEditingPersonalInfo: false));

  Future<void> savePersonalInfo(String name, String email) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    var nextName = state.userName;
    var nextInitials = state.userInitials;
    if (trimmedName.isNotEmpty) {
      nextName = trimmedName;
      final parts = trimmedName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      nextInitials = parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
          : (trimmedName.length >= 2 ? trimmedName.substring(0, 2).toUpperCase() : trimmedName.toUpperCase());
    }
    final nextEmail = trimmedEmail.isNotEmpty ? trimmedEmail : state.userEmail;
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(fullName: nextName, email: nextEmail);
      await LocalAuthStore.updateUser(_currentUser!);
    }
    if (isClosed) return;
    emit(state.copyWith(
      userName: nextName,
      userInitials: nextInitials,
      userEmail: nextEmail,
      isEditingPersonalInfo: false,
    ));
  }

  void setReminders(bool value) => emit(state.copyWith(remindersEnabled: value));

  Future<void> setShareHealthData(bool value) async {
    emit(state.copyWith(shareHealthData: value));
    final user = _currentUser ?? await LocalAuthStore.getCurrentUser();
    if (user != null) {
      await LocalCareBridge.updateAllPatientShare(
        patientId: user.id,
        shareHealthData: value,
      );
    }
  }

  void setAssistantAccess(bool value) => emit(state.copyWith(assistantAccess: value));

  Future<void> loadProfile() async {
    // TODO: Connect to PatientProfileRepository
  }
}
