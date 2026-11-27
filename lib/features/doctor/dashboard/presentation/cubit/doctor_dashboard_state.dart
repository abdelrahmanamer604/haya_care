import 'package:haya_care/features/doctor/dashboard/data/models/doctor_dashboard_models.dart';

class DoctorDashboardState {
  final String doctorName;
  final String doctorInitials;
  final String avatarPath;
  final String specialty;
  final bool isUnderReview;
  final bool isAvailableForFollowUp;
  final int unreadNotifications;
  final int totalPatients;
  final List<DoctorTriagePatientModel> triagePatients;
  final List<DoctorPatientRequestModel> requests;

  const DoctorDashboardState({
    this.doctorName = '',
    this.doctorInitials = 'DR',
    this.avatarPath = '',
    this.specialty = '',
    this.isUnderReview = true,
    this.isAvailableForFollowUp = true,
    this.unreadNotifications = 0,
    this.totalPatients = 0,
    this.triagePatients = const [],
    this.requests = const [],
  });

  int get pendingRequestsCount => requests.length;
  int get needsFollowUpCount => triagePatients.length;
}
