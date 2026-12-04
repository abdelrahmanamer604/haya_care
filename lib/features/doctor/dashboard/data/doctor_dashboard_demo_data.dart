import 'package:haya_care/features/doctor/dashboard/data/models/doctor_dashboard_models.dart';
import 'package:haya_care/l10n/app_localizations.dart';

DoctorDashboardSnapshot getDoctorDashboardDemoSnapshot(S s) {
  return DoctorDashboardSnapshot(
    doctorName: s.doctorDemoName,
    specialty: s.doctorDemoSpecialty,
    isUnderReview: true,
    unreadNotifications: 4,
    totalPatients: 0,
    needsFollowUpCount: 0,
    triagePatients: const [],
    requests: const [],
  );
}
