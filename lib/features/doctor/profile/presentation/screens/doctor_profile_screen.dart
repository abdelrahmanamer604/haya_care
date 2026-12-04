import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/routing/routes.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/profile_photo_actions.dart';
import 'package:haya_care/core/widgets/sticky_pull_header_scroll_view.dart';
import 'package:haya_care/features/doctor/profile/presentation/cubit/doctor_profile_cubit.dart';
import 'package:haya_care/features/doctor/profile/presentation/cubit/doctor_profile_state.dart';
import 'package:haya_care/features/doctor/profile/presentation/widgets/header/doctor_profile_banner_card.dart';
import 'package:haya_care/features/doctor/profile/presentation/widgets/hours/doctor_work_hours_card.dart';
import 'package:haya_care/features/doctor/profile/presentation/widgets/info/doctor_professional_info_card.dart';
import 'package:haya_care/features/doctor/profile/presentation/widgets/preferences/doctor_preferences_card.dart';
import 'package:haya_care/features/doctor/profile/presentation/widgets/sheets/edit_doctor_profile_sheet.dart';
import 'package:haya_care/features/doctor/profile/presentation/widgets/sheets/edit_work_hours_sheet.dart';
import 'package:haya_care/features/doctor/profile/presentation/widgets/toggles/doctor_availability_card.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/main/profile_security_sheets.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorProfileScreen extends StatelessWidget {
  final DoctorProfileCubit cubit;

  const DoctorProfileScreen({super.key, required this.cubit});

  Future<void> _handleSignOut(BuildContext context, S s) async {
    final confirmed = await AppFeedback.showConfirmDialog(
      context,
      title: s.signOutConfirmTitle,
      message: s.signOutConfirmMessage,
      confirmLabel: s.signOut,
      cancelLabel: s.cancelButton,
      confirmColor: AppColors.heartRateRed,
    );
    if (confirmed && context.mounted) {
      await LocalAuthStore.logout();
      if (!context.mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (_) => false);
    }
  }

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
          child: BlocBuilder<DoctorProfileCubit, DoctorProfileState>(
            bloc: cubit,
            builder: (context, state) {
              final profile = state.profile;
              if (profile == null) return const SizedBox.shrink();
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
                  Text(s.doctorProfileTitle, style: context.textTheme.headlineMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                  Text(s.doctorProfileSubtitle, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
                  SizedBox(height: 14.h),
                  DoctorProfileBannerCard(
                    profile: profile,
                    onAvatarTap: () => openProfilePhotoManager(
                      context: context,
                      avatarPath: profile.avatarPath,
                      onPick: cubit.updateAvatar,
                      onDelete: cubit.removeAvatar,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  DoctorProfessionalInfoCard(profile: profile, onEditTap: () => showEditDoctorProfileSheet(context, cubit, profile)),
                  SizedBox(height: 14.h),
                  DoctorAvailabilityCard(profile: profile, onAvailabilityChanged: cubit.toggleAvailability, onAlertsChanged: cubit.toggleAlerts),
                  SizedBox(height: 14.h),
                  DoctorPreferencesCard(cubit: cubit, onSecurityTap: () => showSecuritySessionsSheet(context)),
                  SizedBox(height: 14.h),
                  DoctorWorkHoursCard(
                    slots: profile.workSlots,
                    onEditTap: () => showEditWorkHoursSheet(context, cubit, profile.workSlots),
                  ),
                  SizedBox(height: 16.h),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => _handleSignOut(context, s),
                      style: OutlinedButton.styleFrom(side: BorderSide(color: AppColors.heartRateRed.withValues(alpha: 0.35)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r))),
                      child: Text(s.signOut, style: context.textTheme.labelLarge?.copyWith(color: AppColors.heartRateRed, fontWeight: FontWeight.bold)),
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
