import 'package:haya_care/features/doctor/profile/data/doctor_profile_demo_data.dart';
import 'package:haya_care/features/doctor/profile/data/models/doctor_profile_model.dart';
import 'package:haya_care/features/doctor/profile/domain/repositories/doctor_profile_repository.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorProfileRepositoryImpl implements DoctorProfileRepository {
  DoctorProfileModel? _cached;

  @override
  DoctorProfileModel loadProfile(S s) => _cached ??= getDoctorProfileDemo(s);

  @override
  void updateProfile(DoctorProfileModel profile) => _cached = profile;
}
