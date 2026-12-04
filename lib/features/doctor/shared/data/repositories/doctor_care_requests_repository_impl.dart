import 'package:haya_care/features/doctor/dashboard/data/models/doctor_dashboard_models.dart';
import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/features/doctor/shared/data/doctor_care_requests_demo_data.dart';
import 'package:haya_care/features/doctor/shared/domain/repositories/doctor_care_requests_repository.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorCareRequestsRepositoryImpl implements DoctorCareRequestsRepository {
  final List<DoctorPatientRequestModel> _pending = [];

  @override
  List<DoctorPatientRequestModel> getPendingRequests() => List.unmodifiable(_pending);

  @override
  void loadDemoIncomingRequests(S s) {
    _pending
      ..clear()
      ..addAll(getDemoIncomingPatientRequests(s));
  }

  @override
  DoctorPatientModel? acceptRequest(String requestId, S s) {
    final idx = _pending.indexWhere((r) => r.id == requestId);
    if (idx == -1) return null;
    final req = _pending.removeAt(idx);
    return buildPatientFromCareRequest(req, s);
  }

  @override
  void rejectRequest(String requestId) {
    _pending.removeWhere((r) => r.id == requestId);
  }
}
