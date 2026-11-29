import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/core/services/profile_image_service.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_profile_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';

class PatientProfileCubit extends Cubit<PatientProfileState> {
  LocalUser? _currentUser;

  PatientProfileCubit() : super(const PatientProfileState());

  Future<void> initIfNeeded(S s) async {
    if (state.initialized) return;
    _currentUser = await LocalAuthStore.getCurrentUser();
    final uid = _currentUser?.id ?? 'guest';
    final prefs = await LocalPatientDataStore.loadPrivacyPrefs(uid);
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
      avatarPath: _currentUser?.avatarPath ?? '',
      remindersEnabled: prefs['reminders'] ?? true,
      shareHealthData: prefs['shareHealthData'] ?? false,
      assistantAccess: prefs['assistantAccess'] ?? false,
      isAdmin: _currentUser?.isAdmin ?? false,
      isSuperAdmin: _currentUser?.isSuperAdmin ?? false,
      initialized: true,
    ));
  }

  void startEditingPersonalInfo() => emit(state.copyWith(isEditingPersonalInfo: true));

  void cancelEditingPersonalInfo() => emit(state.copyWith(isEditingPersonalInfo: false));

  Future<void> savePersonalInfo(String name, String email) async {
    final trimmedName = name.trim();
    var nextName = state.userName;
    var nextInitials = state.userInitials;
    if (trimmedName.isNotEmpty) {
      nextName = trimmedName;
      final parts = trimmedName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      nextInitials = parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
          : (trimmedName.length >= 2 ? trimmedName.substring(0, 2).toUpperCase() : trimmedName.toUpperCase());
    }
    final nextEmail = state.userEmail;
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(fullName: nextName);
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

  Future<void> _savePrefs({bool? reminders, bool? share, bool? assistant}) async {
    final uid = _currentUser?.id ?? 'guest';
    await LocalPatientDataStore.savePrivacyPrefs(uid, {
      'reminders': reminders ?? state.remindersEnabled,
      'shareHealthData': share ?? state.shareHealthData,
      'assistantAccess': assistant ?? state.assistantAccess,
    });
  }

  Future<void> setReminders(bool value) async {
    emit(state.copyWith(remindersEnabled: value));
    await _savePrefs(reminders: value);
  }

  Future<void> setShareHealthData(bool value) async {
    emit(state.copyWith(shareHealthData: value));
    await _savePrefs(share: value);
    final user = _currentUser ?? await LocalAuthStore.getCurrentUser();
    if (user != null) {
      await LocalCareBridge.updateAllPatientShare(
        patientId: user.id,
        shareHealthData: value,
      );
    }
  }

  Future<void> setAssistantAccess(bool value) async {
    emit(state.copyWith(assistantAccess: value));
    await _savePrefs(assistant: value);
  }

  Future<PickImageResult> updateAvatar(ImageSource source) async {
    final uid = _currentUser?.id ?? 'guest';
    final res = await ProfileImageService.pickAndSave(source: source, userId: uid);
    if (res.status == PickImageStatus.success && res.path != null) {
      await ProfileImageService.deleteFile(state.avatarPath);
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(avatarPath: res.path);
        await LocalAuthStore.updateUser(_currentUser!);
      }
      if (!isClosed) emit(state.copyWith(avatarPath: res.path));
    }
    return res;
  }

  Future<void> removeAvatar() async {
    await ProfileImageService.deleteFile(state.avatarPath);
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(avatarPath: '');
      await LocalAuthStore.updateUser(_currentUser!);
    }
    if (!isClosed) emit(state.copyWith(avatarPath: ''));
  }

  Future<void> loadProfile() async {
    // TODO: Connect to PatientProfileRepository
  }
}
