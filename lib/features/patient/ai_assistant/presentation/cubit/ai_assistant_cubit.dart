import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/ai_assistant/data/ai_assistant_demo_data.dart';
import 'package:haya_care/features/patient/ai_assistant/presentation/cubit/ai_assistant_state.dart';
import 'package:haya_care/features/patient/ai_assistant/presentation/widgets/ai_assistant_messages.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/data/vital_doctor_alert_helper.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class AiAssistantCubit extends Cubit<AiAssistantState> {
  bool _initialized = false;
  String _uid = 'guest';

  AiAssistantCubit() : super(const AiAssistantState()) {
    LocalPatientDataStore.revision.addListener(_syncPrivacy);
  }

  Future<void> _syncPrivacy() async {
    if (!_initialized || isClosed) return;
    final prefs = await LocalPatientDataStore.loadPrivacyPrefs(_uid);
    final allowed = prefs['assistantAccess'] ?? false;
    if (!isClosed && allowed != state.shareHealthData) {
      emit(AiAssistantState(
        messages: state.messages,
        shareHealthData: allowed,
      ));
    }
  }

  Future<void> initIfNeeded(S s) async {
    if (_initialized) return;
    _initialized = true;
    final user = await LocalAuthStore.getCurrentUser();
    _uid = user?.id ?? 'guest';
    final prefs = await LocalPatientDataStore.loadPrivacyPrefs(_uid);
    final allowed = prefs['assistantAccess'] ?? false;
    if (!isClosed) {
      emit(AiAssistantState(
        messages: [AiChatEntry(text: s.aiWelcomeMessage, isUser: false)],
        shareHealthData: allowed,
      ));
    }
  }

  Future<void> setShareHealthData(bool value) async {
    if (state.shareHealthData == value) return;
    emit(AiAssistantState(messages: state.messages, shareHealthData: value));
    final prefs = await LocalPatientDataStore.loadPrivacyPrefs(_uid);
    prefs['assistantAccess'] = value;
    await LocalPatientDataStore.savePrivacyPrefs(_uid, prefs);
  }

  Future<bool> sendPrompt(String rawText, S s) async {
    final text = rawText.trim();
    if (text.isEmpty) return false;
    String reply;
    if (!state.shareHealthData) {
      reply = s.aiNoDataSharedReply;
    } else {
      final vitals = await LocalPatientDataStore.loadVitals(_uid);
      final meds = await LocalPatientDataStore.loadMeds(_uid);
      if (vitals.isNotEmpty) {
        final v = vitals.first;
        final cat = VitalCategory.values.firstWhere(
          (c) => c.name == v['category'],
          orElse: () => VitalCategory.bloodPressure,
        );
        final catLabel = VitalDoctorAlertHelper.labelForCategory(s, cat);
        final unitLabel = VitalDoctorAlertHelper.unitForCategory(s, cat);
        final ms = int.tryParse(v['id'] as String? ?? '');
        final time = ms != null
            ? DateFormat('h:mm a · d MMM', s.localeName)
                .format(DateTime.fromMillisecondsSinceEpoch(ms))
            : (v['timeLabel'] as String? ?? '');
        reply = '$catLabel: ${v['value']} $unitLabel ($time)';
      } else if (meds.isNotEmpty) {
        reply = '${meds.first['name']} · ${meds.first['schedule']}';
      } else {
        reply = resolveAiAssistantReply(text, s, shareHealthData: true);
      }
    }
    if (!isClosed) {
      emit(AiAssistantState(
        messages: [
          ...state.messages,
          AiChatEntry(text: text, isUser: true),
          AiChatEntry(text: reply, isUser: false),
        ],
        shareHealthData: state.shareHealthData,
      ));
    }
    return true;
  }

  void clearChat(S s) {
    emit(AiAssistantState(
      messages: [AiChatEntry(text: s.aiWelcomeMessage, isUser: false)],
      shareHealthData: state.shareHealthData,
    ));
  }

  @override
  Future<void> close() {
    LocalPatientDataStore.revision.removeListener(_syncPrivacy);
    return super.close();
  }
}
