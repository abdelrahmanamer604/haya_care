import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/features/doctor/messages/data/models/doctor_message_models.dart';
import 'package:haya_care/features/doctor/messages/presentation/cubit/doctor_messages_cubit.dart';
import 'package:haya_care/features/doctor/messages/presentation/cubit/doctor_messages_state.dart';
import 'package:haya_care/features/doctor/messages/presentation/widgets/chat/doctor_chat_bubble.dart';
import 'package:haya_care/features/doctor/messages/presentation/widgets/chat/doctor_chat_detail_header.dart';
import 'package:haya_care/features/doctor/messages/presentation/widgets/chat/doctor_chat_quick_replies.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorChatDetailScreen extends StatefulWidget {
  final DoctorMessagesCubit cubit;
  final String threadId;

  const DoctorChatDetailScreen({super.key, required this.cubit, required this.threadId});

  @override
  State<DoctorChatDetailScreen> createState() => _DoctorChatDetailScreenState();
}

class _DoctorChatDetailScreenState extends State<DoctorChatDetailScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.cubit.markRead(widget.threadId);
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
      }
    });
  }

  void _send(String text, S s) {
    widget.cubit.sendMessage(widget.threadId, text, s.localeName);
    _inputCtrl.clear();
    _scrollToBottom();
  }

  Widget _buildReplyPreview(BuildContext context, S s, DoctorChatMessageModel? reply) {
    if (reply == null) return const SizedBox.shrink();
    final colors = context.appColors;
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(color: colors.navySurface, borderRadius: BorderRadius.circular(12.r)),
      child: Row(
        children: [
          Icon(Icons.reply_rounded, color: AppColors.orangeBadge, size: 16.sp),
          SizedBox(width: 8.w),
          Expanded(child: Text('${s.doctorReplyingToLabel}: ${reply.text}', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.textTheme.bodySmall?.copyWith(color: colors.brandNavy))),
          IconButton(onPressed: () => widget.cubit.setReplyingTo(null), padding: EdgeInsets.zero, constraints: const BoxConstraints(), icon: Icon(Icons.close_rounded, size: 16.sp, color: colors.secondaryText)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: AdaptiveScaffoldWrapper(
          maxContentWidth: 440,
          child: BlocConsumer<DoctorMessagesCubit, DoctorMessagesState>(
            bloc: widget.cubit,
            listenWhen: (p, c) => p.findById(widget.threadId)?.messages.length != c.findById(widget.threadId)?.messages.length,
            listener: (_, _) {
              widget.cubit.markRead(widget.threadId);
              _scrollToBottom();
            },
            builder: (context, state) {
              final thread = state.findById(widget.threadId);
              if (thread == null) return const SizedBox.shrink();
              return Column(
                children: [
                  DoctorChatDetailHeader(
                    initials: thread.initials,
                    avatarPath: thread.peerAvatarPath,
                    name: thread.patientName,
                    lastSeenIso: thread.peerLastSeenIso,
                    onClearChat: () { widget.cubit.clearChat(widget.threadId); AppFeedback.showInfo(context, s.chatClearedSuccess); },
                  ),
                  Divider(height: 1, color: colors.borderColor),
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollCtrl,
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.all(16.w),
                      itemCount: thread.messages.length,
                      itemBuilder: (_, i) {
                        final msg = thread.messages[i];
                        return DoctorChatBubble(
                          message: msg,
                          senderInitials: msg.isFromDoctor ? state.doctorInitials : thread.initials,
                          senderAvatarPath: msg.isFromDoctor ? state.doctorAvatarPath : thread.peerAvatarPath,
                          onReplyTap: () => widget.cubit.setReplyingTo(msg),
                        );
                      },
                    ),
                  ),
                  _buildReplyPreview(context, s, state.replyingTo),
                  DoctorChatQuickReplies(onReplyTap: (txt) => _send(txt, s)),
                  SizedBox(height: 8.h),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputCtrl,
                            decoration: InputDecoration(hintText: s.doctorChatInputHint, filled: true, fillColor: colors.cardBackground, contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h), border: OutlineInputBorder(borderRadius: BorderRadius.circular(24.r), borderSide: BorderSide(color: colors.borderColor))),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        CircleAvatar(radius: 22.r, backgroundColor: AppColors.orangeBadge, child: IconButton(onPressed: () => _send(_inputCtrl.text, s), icon: Icon(Icons.send_rounded, color: AppColors.white, size: 18.sp))),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
