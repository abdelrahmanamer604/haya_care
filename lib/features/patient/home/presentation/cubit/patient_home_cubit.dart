import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_chat_read_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/home/data/health_score_calculator.dart';
import 'package:haya_care/features/patient/home/presentation/cubit/patient_home_state.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/data/vitals_analytics_calculator.dart';

class PatientHomeCubit extends Cubit<PatientHomeState> {
  List<VitalReadingModel> _allReadings = [];
  String _userName = '';
  String _userInitials = '';
  String _avatarPath = '';
  int _chartPeriod = 0;
  int _unreadMessages = 0;
  int _unreadNotifications = 0;
  int _healthScore = 0;
  int _streakDays = 0;
  String _localeName = 'en';

  PatientHomeCubit() : super(const PatientHomeInitial()) {
    LocalAuthStore.revision.addListener(_onStoreChanged);
    LocalPatientDataStore.revision.addListener(_onStoreChanged);
    LocalCareBridge.revision.addListener(_onStoreChanged);
    LocalChatReadStore.revision.addListener(_onStoreChanged);
  }

  void _onStoreChanged() => loadHomeData();

  Future<void> loadHomeData({String? localeName}) async {
    if (localeName != null) _localeName = localeName;
    final user = await LocalAuthStore.getCurrentUser();
    _userName = user?.fullName ?? '';
    _userInitials = user?.initials ?? '';
    _avatarPath = user?.avatarPath ?? '';
    final uid = user?.id ?? 'guest';
    final raw = await LocalPatientDataStore.loadVitals(uid);
    final th = await LocalPatientDataStore.loadThresholds(uid);
    final notifs = await LocalPatientDataStore.loadPatientNotifications(uid);
    _unreadNotifications = notifs.where((n) => n['isUnread'] == true).length;
    _unreadMessages = await LocalChatReadStore.getTotalUnreadForPatient(uid);
    _allReadings = VitalsAnalyticsCalculator.fromRawList(
      raw,
      localeName: _localeName,
      bpMax: th['bpMax'] ?? 135,
      sugarMax: th['sugarMax'] ?? 140,
    );
    final meds = await LocalPatientDataStore.loadMeds(uid);
    final scoreRes = HealthScoreCalculator.compute(readings: _allReadings, meds: meds);
    _healthScore = scoreRes.score;
    _streakDays = scoreRes.streakDays;
    if (!isClosed) _emitLoaded();
  }

  void selectChartPeriod(int period) {
    if (_chartPeriod == period) return;
    _chartPeriod = period;
    _emitLoaded();
  }

  void _emitLoaded() {
    final latest = <VitalCategory, VitalReadingModel>{};
    for (final r in _allReadings) {
      latest.putIfAbsent(r.category, () => r);
    }
    emit(PatientHomeLoaded(
      userName: _userName,
      userInitials: _userInitials,
      avatarPath: _avatarPath,
      latestByCategory: latest,
      selectedChartPeriod: _chartPeriod,
      chartSeries: VitalsAnalyticsCalculator.buildHomeSeries(
        _allReadings,
        _chartPeriod,
      ),
      unreadMessagesCount: _unreadMessages,
      unreadNotificationsCount: _unreadNotifications,
      healthScore: _healthScore,
      streakDays: _streakDays,
    ));
  }

  @override
  Future<void> close() {
    LocalAuthStore.revision.removeListener(_onStoreChanged);
    LocalPatientDataStore.revision.removeListener(_onStoreChanged);
    LocalCareBridge.revision.removeListener(_onStoreChanged);
    LocalChatReadStore.revision.removeListener(_onStoreChanged);
    return super.close();
  }
}
