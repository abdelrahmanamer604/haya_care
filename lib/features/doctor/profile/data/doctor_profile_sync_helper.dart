import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/features/doctor/profile/data/models/doctor_profile_model.dart';

class DoctorProfileSyncHelper {
  DoctorProfileSyncHelper._();

  static DoctorProfileModel applyUser(
    DoctorProfileModel base,
    LocalUser user,
  ) {
    String dash(String v) => v.isNotEmpty ? v : '—';
    final approved = user.isApproved;
    return base.copyWith(
      name: user.fullName,
      specialty: dash(user.specialty),
      clinic: dash(user.hospital),
      experience: dash(user.experience),
      licenseNumber: dash(user.licenseNumber),
      bio: dash(user.bio),
      avatarPath: user.avatarPath,
      initials: user.initials,
      isVerified: approved,
      isAvailable: approved && user.isAvailable,
      workSlots: user.availabilitySlots,
    );
  }

  static Future<LocalUser?> persistInfo(
    LocalUser? user, {
    required String specialty,
    required String clinic,
    required String experience,
    required String bio,
  }) async {
    if (user == null) return null;
    final next = user.copyWith(
      specialty: specialty == '—' ? '' : specialty,
      hospital: clinic == '—' ? '' : clinic,
      experience: experience == '—' ? '' : experience,
      bio: bio == '—' ? '' : bio,
    );
    await LocalAuthStore.updateUser(next);
    return next;
  }
}
