import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:haya_care/core/local_store/local_admin_config.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalAuthStore {
  LocalAuthStore._();

  static const _usersKey = 'hc_local_users_v1';
  static const _currentUserIdKey = 'hc_current_user_id_v1';
  static const _onboardingSeenKey = 'hc_onboarding_seen_v1';
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static Future<bool> hasSeenOnboarding() async => (await SharedPreferences.getInstance()).getBool(_onboardingSeenKey) ?? false;

  static Future<void> markOnboardingSeen() async => (await SharedPreferences.getInstance()).setBool(_onboardingSeenKey, true);

  static Future<List<LocalUser>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    final users = (raw == null || raw.isEmpty)
        ? <LocalUser>[]
        : (jsonDecode(raw) as List<dynamic>)
            .map((e) => LocalUser.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
    final idx = users.indexWhere(
      (u) => u.email.toLowerCase() == LocalAdminConfig.superAdminEmail,
    );
    if (idx == -1) {
      users.add(LocalAdminConfig.buildSeedSuperAdmin());
      await prefs.setString(_usersKey, jsonEncode(users.map((u) => u.toJson()).toList()));
    } else if (!users[idx].isAdmin || !users[idx].isSuperAdmin || users[idx].fullName != LocalAdminConfig.superAdminName) {
      users[idx] = users[idx].copyWith(fullName: LocalAdminConfig.superAdminName, isAdmin: true, isSuperAdmin: true, role: 'patient');
      await prefs.setString(_usersKey, jsonEncode(users.map((u) => u.toJson()).toList()));
    }
    return users;
  }

  static Future<void> saveUsers(List<LocalUser> users) => _saveUsers(users);

  static Future<void> _saveUsers(List<LocalUser> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users.map((u) => u.toJson()).toList()));
    revision.value++;
  }

  static Future<LocalUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_currentUserIdKey);
    if (id == null || id.isEmpty) return null;
    final users = await getAllUsers();
    for (final u in users) {
      if (u.id == id) return u;
    }
    return null;
  }

  static Future<LocalUser> registerUser({
    required String fullName, required String email, required String phone,
    required String password, required String role,
    String specialty = '', String hospital = '', String experience = '',
    String licenseNumber = '', String avatarPath = '',
    String licenseFilePath = '', String qualificationFilePath = '', String cvFilePath = '',
  }) async {
    final users = await getAllUsers();
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == LocalAdminConfig.superAdminEmail) {
      return users.firstWhere((u) => u.email.toLowerCase() == normalizedEmail);
    }
    users.removeWhere((u) => u.email.toLowerCase() == normalizedEmail);
    final user = LocalUser(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim(), email: normalizedEmail, phone: phone.trim(),
      password: password, role: role, specialty: specialty.trim(),
      hospital: hospital.trim(), experience: experience.trim(),
      licenseNumber: licenseNumber.trim(), avatarPath: avatarPath,
      licenseFilePath: licenseFilePath, qualificationFilePath: qualificationFilePath,
      cvFilePath: cvFilePath, lastSeenIso: DateTime.now().toIso8601String(),
      isAvailable: false,
    );
    users.add(user);
    await _saveUsers(users);
    await markOnboardingSeen();
    return user;
  }

  static Future<LocalUser?> loginUser({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final users = await getAllUsers();
    for (var i = 0; i < users.length; i++) {
      final u = users[i];
      if (u.email.toLowerCase() == normalized &&
          (u.password.isEmpty || u.password == password)) {
        final updated = u.copyWith(lastSeenIso: DateTime.now().toIso8601String());
        users[i] = updated;
        await _saveUsers(users);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_currentUserIdKey, updated.id);
        await prefs.setBool(_onboardingSeenKey, true);
        revision.value++;
        return updated;
      }
    }
    return null;
  }

  static Future<LocalUser?> getUserById(String id) async {
    final users = await getAllUsers();
    return users.where((u) => u.id == id).firstOrNull;
  }

  static Future<void> touchLastSeen() async {
    final current = await getCurrentUser();
    if (current != null) {
      await updateUser(current.copyWith(lastSeenIso: DateTime.now().toIso8601String()));
    }
  }

  static Future<void> updateUser(LocalUser updated) async {
    final users = await getAllUsers();
    final idx = users.indexWhere((u) => u.id == updated.id);
    if (idx != -1) {
      final isSuper = updated.isSuperAdmin ||
          updated.email.toLowerCase() == LocalAdminConfig.superAdminEmail;
      users[idx] = isSuper
          ? updated.copyWith(fullName: LocalAdminConfig.superAdminName)
          : updated;
      await _saveUsers(users);
    }
  }

  static Future<List<LocalUser>> getAvailableDoctors() async {
    final users = await getAllUsers();
    return users
        .where((u) => u.role == 'doctor' && u.isAvailable)
        .toList();
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserIdKey);
    revision.value++;
  }
}
