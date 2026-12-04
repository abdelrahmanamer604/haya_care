import 'package:haya_care/features/doctor/profile/data/models/doctor_profile_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

DoctorProfileModel getDoctorProfileDemo(S s) => DoctorProfileModel(
      name: s.doctorDemoName,
      specialty: s.doctorDemoSpecialty,
      clinic: s.doctorDemoClinic,
      experience: s.doctorDemoExperience,
      licenseNumber: 'SCFHS-28491',
      bio: s.doctorDemoBio,
      isVerified: true,
    );
