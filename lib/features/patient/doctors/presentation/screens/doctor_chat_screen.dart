import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/local_store/last_seen_formatter.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/features/patient/doctors/data/models/chat_message_model.dart';
import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/doctor_chat_cubit.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/doctor_chat_state.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctor_chat_bubble.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctor_chat_header.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctor_chat_input_bar.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctor_chat_vital_card.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctor_chat_vital_picker_sheet.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorChatScreen extends StatefulWidget {
  final DoctorModel doctor;
  const DoctorChatScreen({super.key, required this.doctor});

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  final DoctorChatCubit _cubit = DoctorChatCubit();
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit.loadMessages(widget.doctor.id, localeName: S.of(context)!.localeName);
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _cubit.close();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _confirmClear(S s) async {
    final ok = await AppFeedback.showConfirmDialog(
      context,
      title: s.clearChatConfirmTitle,
      message: s.clearChatConfirmMessage,
      confirmLabel: s.clearChatAction,
      cancelLabel: s.cancelButton,
      confirmColor: AppColors.heartRateRed,
    );
    if (ok) await _cubit.clearChat();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        body: BlocConsumer<DoctorChatCubit, DoctorChatState>(
          bloc: _cubit,
          listenWhen: (p, c) => p.messages.length != c.messages.length,
          listener: (_, _) => _scrollToBottom(),
          builder: (context, state) => Column(
            children: [
              DoctorChatHeader(
                doctor: widget.doctor,
                avatarPath: state.peerAvatarPath ?? widget.doctor.avatarPath,
                onBack: () => context.pop(),
                onClearChat: () => _confirmClear(s),
                statusText: formatLastSeen(state.peerLastSeenIso, s),
                isOnline: isPeerOnline(state.peerLastSeenIso),
              ),
              Expanded(
                child: AdaptiveScaffoldWrapper(
                  maxContentWidth: 440,
                  child: ListView.separated(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
                    itemCount: state.messages.length + 1,
                    separatorBuilder: (_, _) => SizedBox(height: 12.h),
                    itemBuilder: (_, index) {
                      if (index == 0) {
                        return Center(
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
                            decoration: BoxDecoration(color: colors.inputBackground, borderRadius: BorderRadius.circular(14.r)),
                            child: Text(s.chatToday, style: textTheme.labelSmall?.copyWith(fontSize: 11.sp, color: colors.secondaryText)),
                          ),
                        );
                      }
                      final msg = state.messages[index - 1];
                      return msg.type == ChatMessageType.vitalReading
                          ? DoctorChatVitalCard(message: msg)
                          : DoctorChatBubble(message: msg, senderInitials: msg.isFromPatient ? (state.patientInitials ?? 'HC') : widget.doctor.initials, senderAvatarPath: msg.isFromPatient ? (state.patientAvatarPath ?? '') : (state.peerAvatarPath ?? widget.doctor.avatarPath), onReply: () => _cubit.setReplyingTo(msg));
                    },
                  ),
                ),
              ),
              if (state.replyingTo != null)
                Container(
                  color: colors.cardBackground,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  child: Row(
                    children: [
                      Icon(Icons.reply_rounded, size: 16.sp, color: AppColors.orangeBadge),
                      SizedBox(width: 8.w),
                      Expanded(child: Text('${s.doctorReplyingToLabel}: ${state.replyingTo!.text}', maxLines: 1, overflow: TextOverflow.ellipsis, style: textTheme.labelSmall?.copyWith(color: colors.brandNavy))),
                      InkWell(onTap: () => _cubit.setReplyingTo(null), child: Icon(Icons.close_rounded, size: 16.sp, color: colors.secondaryText)),
                    ],
                  ),
                ),
              DoctorChatInputBar(
                controller: _textController,
                onSend: () {
                  final text = _textController.text.trim();
                  if (text.isEmpty) return;
                  _cubit.sendTextMessage(text, s.chatJustNow);
                  _textController.clear();
                  _scrollToBottom();
                },
                onAttachVital: () => showDoctorChatVitalPickerSheet(context: context, cubit: _cubit, onSent: _scrollToBottom),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
