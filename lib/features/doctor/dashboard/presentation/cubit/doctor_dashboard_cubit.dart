import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_doctor_notifications_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/doctor/dashboard/data/models/doctor_dashboard_models.dart';
import 'package:haya_care/features/doctor/dashboard/data/repositories/doctor_dashboard_repository_impl.dart';
import 'package:haya_care/features/doctor/dashboard/domain/repositories/doctor_dashboard_repository.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/cubit/doctor_dashboard_state.dart';
import 'package:haya_care/features/doctor/notifications/domain/repositories/doctor_notifications_repository.dart';
import 'package:haya_care/features/doctor/patients/data/doctor_patient_triage_helper.dart';
import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/features/doctor/patients/domain/repositories/doctor_patients_repository.dart';
import 'package:haya_care/features/doctor/shared/domain/repositories/doctor_care_requests_repository.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorDashboardCubit extends Cubit<DoctorDashboardState> {
  final DoctorDashboardRepository _dashboardRepo;
  final DoctorPatientsRepository _patientsRepo;
  final DoctorNotificationsRepository _notifsRepo;
  final VoidCallback? onPatientsChanged;

  bool _initialized = false;
  String _doctorId = '';
  String _doctorName = '';
  String _doctorInitials = 'DR';
  String _avatarPath = '';
  String _specialty = '';
  bool _isUnderReview = true;
  bool _isAvailable = false;
  List<DoctorPatientRequestModel> _localPending = [];
  S? _lastS;

  DoctorDashboardCubit(
    DoctorCareRequestsRepository _,
    this._patientsRepo,
    this._notifsRepo, {
    DoctorDashboardRepository? dashboardRepo,
    this.onPatientsChanged,
  })  : _dashboardRepo = dashboardRepo ?? DoctorDashboardRepositoryImpl(),
        super(const DoctorDashboardState()) {
    LocalCareBridge.revision.addListener(_onBridgeChanged);
    LocalAuthStore.revision.addListener(_onBridgeChanged);
    LocalPatientDataStore.revision.addListener(_onBridgeChanged);
    LocalDoctorNotificationsStore.revision.addListener(_onBridgeChanged);
  }

  void _onBridgeChanged() {
    if (_lastS != null) _syncFromLocalStore(_lastS!);
  }

  Future<void> initIfNeeded(S s) async {
    _lastS = s;
    if (_initialized) return;
    _initialized = true;
    final snap = _dashboardRepo.loadSnapshot(s);
    _doctorName = snap.doctorName;
    _specialty = snap.specialty;
    await _notifsRepo.initIfNeeded(s);
    await _syncFromLocalStore(s);
  }

  Future<void> _syncFromLocalStore(S s) async {
    final user = await LocalAuthStore.getCurrentUser();
    if (user != null && user.role == 'doctor') {
      _doctorId = user.id;
      _doctorName = user.fullName;
      _doctorInitials = user.initials;
      _avatarPath = user.avatarPath;
      _specialty = user.specialty.isNotEmpty ? user.specialty : _specialty;
      _isAvailable = user.isAvailable;
      _isUnderReview = !user.isApproved;
    }
    final allReqs = await LocalCareBridge.getAllRequests();
    final forDoc = allReqs.where((r) => r.doctorId == _doctorId).toList();
    _localPending = forDoc
        .where((r) => r.status == 'pending')
        .map((r) => DoctorPatientRequestModel(
              id: r.id,
              initials: DoctorPatientTriageHelper.initials(r.patientName),
              name: r.patientName,
              requestedAgo: s.justNow,
              hasSharedData: r.shareHealthData,
            ))
        .toList();

    await _notifsRepo.refresh(s);
    final acceptedReqs = forDoc.where((r) => r.status == 'accepted').toList();
    final acceptedIds = acceptedReqs.map((r) => r.patientId).toSet();
    for (final existing in _patientsRepo.getPatients()) {
      if (!acceptedIds.contains(existing.id)) {
        _patientsRepo.removePatient(existing.id);
      }
    }
    for (final req in acceptedReqs) {
      final model = await DoctorPatientTriageHelper.buildPatient(req: req, doctorName: _doctorName, s: s);
      _patientsRepo.removePatient(req.patientId);
      _patientsRepo.addPatient(model);
    }
    if (!isClosed) { refresh(); onPatientsChanged?.call(); }
  }

  void refresh() {
    final triage = _patientsRepo.getPatients()
        .where((p) => p.hasConsented && (p.priority == DoctorPatientPriority.high || p.priority == DoctorPatientPriority.medium))
        .map((p) => DoctorTriagePatientModel(
              id: p.id, initials: p.initials, name: p.name, readingSummary: p.summary,
              timeAgo: p.readings.isNotEmpty ? p.readings.first.timeAgo : '', actionHint: p.statusHint,
              priority: p.priority == DoctorPatientPriority.high ? DoctorTriagePriority.high : DoctorTriagePriority.medium,
            ))
        .toList();
    emit(DoctorDashboardState(
      doctorName: _doctorName, doctorInitials: _doctorInitials, avatarPath: _avatarPath,
      specialty: _specialty, isUnderReview: _isUnderReview,
      isAvailableForFollowUp: _isAvailable, unreadNotifications: _notifsRepo.unreadCount,
      totalPatients: _patientsRepo.getPatients().length, triagePatients: triage,
      requests: _isAvailable ? _localPending : const [],
    ));
  }

  void setAvailable(bool value) {
    if (_isUnderReview) return;
    _isAvailable = value;
    refresh();
  }

  Future<void> acceptRequest(String id, S s) async {
    if (_isUnderReview) return;
    await LocalCareBridge.respondToRequest(requestId: id, accept: true);
    await _syncFromLocalStore(s);
  }

  Future<void> rejectRequest(String id) async {
    if (_isUnderReview) return;
    await LocalCareBridge.respondToRequest(requestId: id, accept: false);
    if (_lastS != null) await _syncFromLocalStore(_lastS!);
  }

  @override
  Future<void> close() {
    LocalCareBridge.revision.removeListener(_onBridgeChanged);
    LocalAuthStore.revision.removeListener(_onBridgeChanged);
    LocalPatientDataStore.revision.removeListener(_onBridgeChanged);
    LocalDoctorNotificationsStore.revision.removeListener(_onBridgeChanged);
    return super.close();
  }
}
