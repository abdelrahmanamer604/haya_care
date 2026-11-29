import 'package:haya_care/core/local_store/local_admin_config.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';

enum AdminPromoteResult { success, notFound, isDoctor, alreadyAdmin }

class LocalAdminStore {
  LocalAdminStore._();

  static Future<List<LocalUser>> getAllDoctors() async {
    final users = await LocalAuthStore.getAllUsers();
    return users.where((u) => u.role == 'doctor').toList();
  }

  static Future<void> setDoctorApproval(String doctorId, bool approved) async {
    final users = await LocalAuthStore.getAllUsers();
    for (var i = 0; i < users.length; i++) {
      if (users[i].id == doctorId && users[i].role == 'doctor') {
        users[i] = users[i].copyWith(isApproved: approved);
        break;
      }
    }
    await LocalAuthStore.saveUsers(users);
  }

  static Future<List<LocalUser>> getAdminUsers() async {
    final users = await LocalAuthStore.getAllUsers();
    return users.where((u) => u.isAdmin || u.isSuperAdmin).toList();
  }

  static Future<AdminPromoteResult> promotePatientByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    final users = await LocalAuthStore.getAllUsers();
    final idx = users.indexWhere((u) => u.email.toLowerCase() == normalized);
    if (idx == -1) return AdminPromoteResult.notFound;
    final target = users[idx];
    if (target.role == 'doctor') return AdminPromoteResult.isDoctor;
    if (target.isAdmin || target.isSuperAdmin) {
      return AdminPromoteResult.alreadyAdmin;
    }
    users[idx] = target.copyWith(isAdmin: true, isSuperAdmin: false);
    await LocalAuthStore.saveUsers(users);
    return AdminPromoteResult.success;
  }

  static Future<bool> demoteAdmin({
    required String targetUserId,
    required LocalUser actingUser,
  }) async {
    if (!actingUser.isSuperAdmin) return false;
    final users = await LocalAuthStore.getAllUsers();
    final idx = users.indexWhere((u) => u.id == targetUserId);
    if (idx == -1) return false;
    final target = users[idx];
    if (target.isSuperAdmin ||
        target.email.toLowerCase() == LocalAdminConfig.superAdminEmail) {
      return false;
    }
    users[idx] = target.copyWith(isAdmin: false, isSuperAdmin: false);
    await LocalAuthStore.saveUsers(users);
    return true;
  }
}
