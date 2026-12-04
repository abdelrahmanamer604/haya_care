import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/constants/app_assets.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/empty_state_widget.dart';
import 'package:haya_care/features/doctor/notifications/presentation/cubit/doctor_notifications_cubit.dart';
import 'package:haya_care/features/doctor/notifications/presentation/cubit/doctor_notifications_state.dart';
import 'package:haya_care/features/doctor/notifications/presentation/widgets/cards/doctor_notification_card.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorNotificationsScreen extends StatelessWidget {
  final DoctorNotificationsCubit cubit;

  const DoctorNotificationsScreen({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: AdaptiveScaffoldWrapper(
          maxContentWidth: 440,
          child: BlocBuilder<DoctorNotificationsCubit, DoctorNotificationsState>(
            bloc: cubit,
            builder: (context, state) => Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 6.h),
                  child: Row(
                    children: [
                      IconButton(onPressed: () => Navigator.of(context).pop(), icon: Icon(context.backChevron, color: colors.brandNavy)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.doctorNotificationsNav, style: context.textTheme.titleLarge?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                            Text(s.doctorNotifSubtitle, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.sp)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(onPressed: cubit.markAllRead, child: Text(s.markAllReadAction, style: context.textTheme.labelSmall?.copyWith(color: AppColors.primaryBlue, fontWeight: FontWeight.bold))),
                      TextButton(onPressed: cubit.clearRead, child: Text(s.deleteReadAction, style: context.textTheme.labelSmall?.copyWith(color: AppColors.heartRateRed, fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
                Expanded(
                  child: state.items.isEmpty
                      ? EmptyStateWidget(icon: Icons.notifications_off_outlined, lottieAsset: AppAssets.animEmptyNotifications, title: s.doctorNotifEmptyTitle, subtitle: s.doctorNotifEmptySubtitle)
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 24.h),
                          itemCount: state.items.length,
                          itemBuilder: (_, i) => DoctorNotificationCard(item: state.items[i], onTap: () => cubit.markRead(i)),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
