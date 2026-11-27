import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/sticky_pull_header_scroll_view.dart';
import 'package:haya_care/features/doctor/messages/presentation/cubit/doctor_messages_cubit.dart';
import 'package:haya_care/features/doctor/messages/presentation/cubit/doctor_messages_state.dart';
import 'package:haya_care/features/doctor/messages/presentation/screens/doctor_chat_detail_screen.dart';
import 'package:haya_care/features/doctor/messages/presentation/widgets/threads/doctor_message_thread_tile.dart';
import 'package:haya_care/features/doctor/shared/presentation/widgets/doctor_empty_state_animation.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorMessagesScreen extends StatefulWidget {
  final DoctorMessagesCubit cubit;

  const DoctorMessagesScreen({super.key, required this.cubit});

  @override
  State<DoctorMessagesScreen> createState() => _DoctorMessagesScreenState();
}

class _DoctorMessagesScreenState extends State<DoctorMessagesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final cubit = widget.cubit;
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        body: SafeArea(
          bottom: false,
          child: AdaptiveScaffoldWrapper(
            maxContentWidth: 440,
            child: BlocBuilder<DoctorMessagesCubit, DoctorMessagesState>(
              bloc: cubit,
              builder: (context, state) {
                final items = state.filteredThreads;
                return StickyPullHeaderScrollView(
                  headerHeight: 42,
                  header: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.favorite_border_rounded, color: AppColors.orangeBadge, size: 20.sp),
                      SizedBox(width: 6.w),
                      RichText(
                        text: TextSpan(
                          style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: colors.brandNavy),
                          children: [const TextSpan(text: 'Haya'), TextSpan(text: 'Care', style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: AppColors.orangeBadge))],
                        ),
                      ),
                    ],
                  ),
                  children: [
                    Text(s.doctorMessagesNav, style: context.textTheme.headlineMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                    Text(s.doctorMessagesSubtitle, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
                    SizedBox(height: 14.h),
                    TextField(
                      controller: _searchCtrl,
                      onChanged: cubit.setSearchQuery,
                      decoration: InputDecoration(
                        hintText: s.doctorSearchMessagesHint,
                        prefixIcon: Icon(Icons.mail_outline_rounded, color: colors.secondaryText, size: 20.sp),
                        filled: true,
                        fillColor: colors.cardBackground,
                        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r), borderSide: BorderSide(color: colors.borderColor)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r), borderSide: BorderSide(color: colors.borderColor)),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    if (state.allThreads.isEmpty)
                      DoctorEmptyStateAnimation(type: DoctorEmptyAnimationType.noMessages, title: s.doctorEmptyMessagesTitle, subtitle: s.doctorEmptyMessagesSub)
                    else if (items.isEmpty)
                      DoctorEmptyStateAnimation(type: DoctorEmptyAnimationType.noSearchResults, title: s.doctorEmptySearchTitle, subtitle: s.doctorEmptySearchSub, actionLabel: s.resetSearchAction, onActionTap: () { _searchCtrl.clear(); cubit.resetSearch(); })
                    else
                      ...items.map((t) => DoctorMessageThreadTile(thread: t, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorChatDetailScreen(cubit: cubit, threadId: t.id))))),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
