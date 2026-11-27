import 'package:haya_care/features/doctor/dashboard/data/models/doctor_dashboard_models.dart';
import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

/// Contract for Patient <-> Doctor care requests.
/// Swap implementation with API/Firebase when connecting real patient requests.
abstract class DoctorCareRequestsRepository {
  List<DoctorPatientRequestModel> getPendingRequests();
  void loadDemoIncomingRequests(S s);
  DoctorPatientModel? acceptRequest(String requestId, S s);
  void rejectRequest(String requestId);
}
