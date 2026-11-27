import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/patient/ai_assistant/data/ai_assistant_demo_data.dart';
import 'package:haya_care/features/patient/ai_assistant/presentation/cubit/ai_assistant_state.dart';
import 'package:haya_care/features/patient/ai_assistant/presentation/widgets/ai_assistant_messages.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class AiAssistantCubit extends Cubit<AiAssistantState> {
  bool _initialized = false;

  AiAssistantCubit() : super(const AiAssistantState());

  void initIfNeeded(S s) {
    if (_initialized) return;
    _initialized = true;
    emit(AiAssistantState(messages: [AiChatEntry(text: s.aiWelcomeMessage, isUser: false)], shareHealthData: state.shareHealthData));
  }

  void setShareHealthData(bool value) {
    if (state.shareHealthData == value) return;
    emit(AiAssistantState(messages: state.messages, shareHealthData: value));
  }

  bool sendPrompt(String rawText, S s) {
    final text = rawText.trim();
    if (text.isEmpty) return false;
    final reply = resolveAiAssistantReply(text, s, shareHealthData: state.shareHealthData);
    emit(AiAssistantState(
      messages: [...state.messages, AiChatEntry(text: text, isUser: true), AiChatEntry(text: reply, isUser: false)],
      shareHealthData: state.shareHealthData,
    ));
    return true;
  }

  void clearChat(S s) {
    emit(AiAssistantState(messages: [AiChatEntry(text: s.aiWelcomeMessage, isUser: false)], shareHealthData: state.shareHealthData));
  }
}
