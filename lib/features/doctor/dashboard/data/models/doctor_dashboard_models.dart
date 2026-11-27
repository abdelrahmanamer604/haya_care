enum DoctorTriagePriority { high, medium, silent3Days }

class DoctorTriagePatientModel {
  final String id;
  final String initials;
  final String name;
  final String readingSummary;
  final String timeAgo;
  final String actionHint;
  final DoctorTriagePriority priority;

  const DoctorTriagePatientModel({
    required this.id,
    required this.initials,
    required this.name,
    required this.readingSummary,
    required this.timeAgo,
    required this.actionHint,
    required this.priority,
  });
}

class DoctorPatientRequestModel {
  final String id;
  final String initials;
  final String name;
  final String requestedAgo;
  final bool hasSharedData;

  const DoctorPatientRequestModel({
    required this.id,
    required this.initials,
    required this.name,
    required this.requestedAgo,
    required this.hasSharedData,
  });
}

class DoctorDashboardSnapshot {
  final String doctorName;
  final String specialty;
  final bool isUnderReview;
  final int unreadNotifications;
  final int totalPatients;
  final int needsFollowUpCount;
  final List<DoctorTriagePatientModel> triagePatients;
  final List<DoctorPatientRequestModel> requests;

  const DoctorDashboardSnapshot({
    required this.doctorName,
    required this.specialty,
    required this.isUnderReview,
    required this.unreadNotifications,
    required this.totalPatients,
    required this.needsFollowUpCount,
    required this.triagePatients,
    required this.requests,
  });
}
