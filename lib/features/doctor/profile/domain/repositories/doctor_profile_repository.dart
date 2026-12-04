import 'package:haya_care/features/doctor/profile/data/models/doctor_profile_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

abstract class DoctorProfileRepository {
  DoctorProfileModel loadProfile(S s);
  void updateProfile(DoctorProfileModel profile);
}
