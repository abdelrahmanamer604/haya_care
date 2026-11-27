import 'package:haya_care/features/patient/ai_assistant/presentation/widgets/ai_assistant_messages.dart';

class AiAssistantState {
  final List<AiChatEntry> messages;
  final bool shareHealthData;

  const AiAssistantState({
    this.messages = const [],
    this.shareHealthData = false,
  });
}
