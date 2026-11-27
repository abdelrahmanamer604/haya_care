import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/local_store/last_seen_formatter.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/features/doctor/messages/data/models/doctor_message_models.dart';
import 'package:haya_care/features/doctor/messages/presentation/cubit/doctor_messages_cubit.dart';
import 'package:haya_care/features/doctor/messages/presentation/cubit/doctor_messages_state.dart';
import 'package:haya_care/features/doctor/messages/presentation/widgets/chat/doctor_chat_bubble.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.cubit.markRead(widget.threadId));
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _send(String text, S s) {
    widget.cubit.sendMessage(widget.threadId, text, s.localeName);
    _inputCtrl.clear();
  }

  Widget _buildHeader(BuildContext context, S s, String initials, String name, String lastSeenIso) {
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 8.h),
      child: Row(
        children: [
          IconButton(onPressed: () => Navigator.of(context).pop(), icon: Icon(context.backChevron, color: colors.brandNavy)),
          Container(width: 38.w, height: 38.w, decoration: BoxDecoration(color: colors.navySurface, borderRadius: BorderRadius.circular(12.r)), alignment: Alignment.center, child: Text(initials, style: context.textTheme.labelMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold))),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.textTheme.titleMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                Text(formatLastSeen(lastSeenIso, s), style: context.textTheme.labelSmall?.copyWith(color: colors.secondaryText, fontSize: 10.5.sp)),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () { widget.cubit.clearChat(widget.threadId); AppFeedback.showInfo(context, s.chatClearedSuccess); },
            icon: Icon(Icons.delete_sweep_outlined, color: AppColors.heartRateRed, size: 18.sp),
            label: Text(s.clearChatAction, style: context.textTheme.labelSmall?.copyWith(color: AppColors.heartRateRed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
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
          child: BlocBuilder<DoctorMessagesCubit, DoctorMessagesState>(
            bloc: widget.cubit,
            builder: (context, state) {
              final thread = state.findById(widget.threadId);
              if (thread == null) return const SizedBox.shrink();
              return Column(
                children: [
                  _buildHeader(context, s, thread.initials, thread.patientName, thread.peerLastSeenIso),
                  Divider(height: 1, color: colors.borderColor),
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.all(16.w),
                      itemCount: thread.messages.length,
                      itemBuilder: (_, i) => DoctorChatBubble(message: thread.messages[i], onReplyTap: () => widget.cubit.setReplyingTo(thread.messages[i])),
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
