import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/constants/app_assets.dart';
import 'package:haya_care/core/routing/routes.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/empty_state_widget.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_messages_cubit.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/patient_messages_state.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/messages/message_thread_tile.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/shared/profile_sub_header.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientMessagesScreen extends StatefulWidget {
  const PatientMessagesScreen({super.key});

  @override
  State<PatientMessagesScreen> createState() => _PatientMessagesScreenState();
}

class _PatientMessagesScreenState extends State<PatientMessagesScreen> {
  final PatientMessagesCubit _cubit = PatientMessagesCubit();
  final TextEditingController _searchController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit.loadThreads(S.of(context)!);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _cubit.close();
    super.dispose();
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
        body: SafeArea(
          bottom: false,
          child: AdaptiveScaffoldWrapper(
            maxContentWidth: 440,
            child: BlocBuilder<PatientMessagesCubit, PatientMessagesState>(
              bloc: _cubit,
              builder: (context, state) {
                final entries = _cubit.filteredEntries();
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 28.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProfileSubHeader(title: s.messagesTitle, subtitle: s.messagesPageSubtitle),
                      SizedBox(height: 18.h),
                      TextField(
                        controller: _searchController,
                        onChanged: _cubit.setSearchQuery,
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13.sp),
                        decoration: InputDecoration(
                          hintText: s.searchConversationsHint,
                          prefixIcon: Icon(Icons.mail_outline_rounded, size: 19.sp, color: colors.secondaryText),
                          suffixIcon: state.searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: Icon(Icons.close_rounded, size: 18.sp, color: colors.secondaryText),
                                  onPressed: () {
                                    _searchController.clear();
                                    _cubit.clearSearch();
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: colors.cardBackground,
                          contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: colors.borderColor)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: colors.borderColor)),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      if (entries.isEmpty)
                        EmptyStateWidget(
                          icon: Icons.chat_bubble_outline_rounded,
                          lottieAsset: AppAssets.animEmptyChat,
                          title: s.noMessagesFound,
                          subtitle: s.noMessagesFoundSub,
                          actionLabel: state.searchQuery.isEmpty ? null : s.resetSearchAction,
                          onAction: state.searchQuery.isEmpty
                              ? null
                              : () {
                                  _searchController.clear();
                                  _cubit.clearSearch();
                                },
                        )
                      else
                        ...List.generate(entries.length, (i) {
                          final entry = entries[i];
                          final item = entry.thread;
                          return Column(
                            children: [
                              MessageThreadTile(
                                name: item.name,
                                lastMessage: item.lastMessage,
                                time: item.time,
                                unreadCount: item.unreadCount,
                                imagePath: item.imagePath,
                                initials: item.initials,
                                onTap: () => context.pushNamed(Routes.doctorChat, arguments: entry.doctor),
                              ),
                              if (i < entries.length - 1)
                                Divider(height: 1, color: colors.borderColor.withValues(alpha: 0.5)),
                            ],
                          );
                        }),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
