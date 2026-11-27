import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_care_models.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/doctor/dashboard/data/models/doctor_dashboard_models.dart';
import 'package:haya_care/features/doctor/dashboard/data/repositories/doctor_dashboard_repository_impl.dart';
import 'package:haya_care/features/doctor/dashboard/domain/repositories/doctor_dashboard_repository.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/cubit/doctor_dashboard_state.dart';
import 'package:haya_care/features/doctor/notifications/domain/repositories/doctor_notifications_repository.dart';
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
    _notifsRepo.initIfNeeded(s);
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
              initials: _initials(r.patientName),
              name: r.patientName,
              requestedAgo: s.justNow,
              hasSharedData: r.shareHealthData,
            ))
        .toList();

    for (final req in forDoc.where((r) => r.status == 'accepted')) {
      final model = await _buildAcceptedPatient(req, s);
      _patientsRepo.removePatient(req.patientId);
      _patientsRepo.addPatient(model);
    }
    if (!isClosed) { refresh(); onPatientsChanged?.call(); }
  }

  Future<DoctorPatientModel> _buildAcceptedPatient(CareRequestRecord req, S s) async {
    final readings = <DoctorPatientReading>[];
    if (req.shareHealthData) {
      for (final r in await LocalPatientDataStore.loadVitals(req.patientId)) {
        readings.add(DoctorPatientReading(
          label: r['category'] as String? ?? s.bloodPressure, value: r['value'] as String? ?? '',
          unit: r['unit'] as String? ?? '', timeAgo: r['timeLabel'] as String? ?? s.justNow,
        ));
      }
    }
    final summary = req.shareHealthData
        ? (readings.isNotEmpty ? '${readings.first.value} ${readings.first.unit}' : s.patientDataSharedLabel)
        : s.patientDataNotShared;
    return DoctorPatientModel(
      id: req.patientId, initials: _initials(req.patientName), name: req.patientName, summary: summary,
      statusHint: req.shareHealthData ? s.doctorFilterStable : s.patientDataNotShared,
      priority: req.shareHealthData ? DoctorPatientPriority.normal : DoctorPatientPriority.restricted,
      hasConsented: req.shareHealthData, thresholdSetBy: _doctorName, readings: readings,
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts.isNotEmpty ? parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase() : 'P';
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
    _isAvailable = value;
    refresh();
  }

  Future<void> simulateAdminApproval(S s) async {
    _isUnderReview = false;
    final user = await LocalAuthStore.getCurrentUser();
    if (user != null && user.role == 'doctor') {
      await LocalAuthStore.updateUser(user.copyWith(isApproved: true));
    }
    if (!isClosed) refresh();
  }

  Future<void> acceptRequest(String id, S s) async {
    await LocalCareBridge.respondToRequest(requestId: id, accept: true);
    await _syncFromLocalStore(s);
  }

  Future<void> rejectRequest(String id) async {
    await LocalCareBridge.respondToRequest(requestId: id, accept: false);
    if (_lastS != null) await _syncFromLocalStore(_lastS!);
  }

  @override
  Future<void> close() {
    LocalCareBridge.revision.removeListener(_onBridgeChanged);
    LocalAuthStore.revision.removeListener(_onBridgeChanged);
    return super.close();
  }
}
