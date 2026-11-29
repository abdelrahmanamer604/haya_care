import 'package:haya_care/core/local_store/local_user_model.dart';

class LocalAdminConfig {
  LocalAdminConfig._();

  static const String superAdminId = 'super_admin_amr';
  static const String superAdminEmail = 'amr6049@gmail.com';
  static const String superAdminPassword = '123456789aa';
  static const String superAdminName = 'دعم HayaCare';

  static LocalUser buildSeedSuperAdmin() => LocalUser(
        id: superAdminId,
        fullName: superAdminName,
        email: superAdminEmail,
        phone: '+201012345678',
        password: superAdminPassword,
        role: 'patient',
        isAdmin: true,
        isSuperAdmin: true,
        lastSeenIso: DateTime.now().toIso8601String(),
      );
}
