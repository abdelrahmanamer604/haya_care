import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/routing/routes.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/app_button.dart';
import 'package:haya_care/core/widgets/app_delete_outline_button.dart';
import 'package:haya_care/core/widgets/tap_scale_widget.dart';
import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/doctor_profile_view_cubit.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/doctor_profile_view_state.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctor_profile_info_cards.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctor_profile_summary_card.dart';
import 'package:haya_care/features/patient/doctors/presentation/widgets/doctor_rating_dialog.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorProfileScreen extends StatefulWidget {
  final DoctorModel doctor;
  const DoctorProfileScreen({super.key, required this.doctor});

  @override
  State<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  final DoctorProfileViewCubit _cubit = DoctorProfileViewCubit();

  @override
  void initState() {
    super.initState();
    _cubit.load(widget.doctor);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;
    return BlocBuilder<DoctorProfileViewCubit, DoctorProfileViewState>(
      bloc: _cubit,
      builder: (context, state) {
        final (statusLabel, statusColor, statusBg) = switch (state.status) {
          DoctorCareStatus.none => (s.relationNone, colors.secondaryText, colors.inputBackground),
          DoctorCareStatus.pending => (s.relationPending, AppColors.warningAmber, colors.warningSurface),
          DoctorCareStatus.active => (s.relationActive, AppColors.successGreen, colors.greenSurface),
        };
        return Scaffold(
          backgroundColor: context.theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: AdaptiveScaffoldWrapper(
              maxContentWidth: 440,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TapScaleWidget(
                      scale: 0.94,
                      onTap: () => context.pop(),
                      child: Container(
                        width: 42.r, height: 42.r,
                        decoration: BoxDecoration(color: colors.cardBackground, borderRadius: BorderRadius.circular(14.r), boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 10, offset: Offset(0, 2))]),
                        alignment: Alignment.center,
                        child: Icon(context.backChevron, color: colors.primaryText, size: 22.sp),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(s.doctorProfileTitle, style: textTheme.headlineMedium?.copyWith(fontSize: 24.sp, fontWeight: FontWeight.bold, color: colors.brandNavy)),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                        decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(20.r)),
                        child: Text(statusLabel, style: textTheme.labelSmall?.copyWith(fontSize: 10.5.sp, fontWeight: FontWeight.bold, color: statusColor)),
                      ),
                    ]),
                    SizedBox(height: 16.h),
                    DoctorProfileSummaryCard(doctor: widget.doctor, ratingOverride: state.rating),
                    SizedBox(height: 14.h),
                    DoctorProfileInfoCards(doctor: widget.doctor),
                    SizedBox(height: 12.h),
                    SwitchListTile(
                      contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                      value: state.shareData, activeThumbColor: AppColors.orangeBadge, onChanged: _cubit.toggleShare,
                      title: Text(s.shareHealthDataOption, style: textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                      subtitle: Text(s.shareHealthDataOptionSub, style: textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
                    ),
                    SizedBox(height: 12.h),
                    if (state.status == DoctorCareStatus.none)
                      AppButton(text: s.requestFollowUp, leadingIcon: Icons.medical_information_outlined, onPressed: () async { await _cubit.sendRequest(widget.doctor); if (context.mounted) AppFeedback.showSuccess(context, s.followUpRequestedMsg(widget.doctor.name)); })
                    else if (state.status == DoctorCareStatus.pending)
                      AppDeleteOutlineButton(label: s.cancelCareRequestButton, borderRadius: 14, onPressed: () async { await _cubit.cancelRequest(widget.doctor.id); if (context.mounted) AppFeedback.showInfo(context, s.careRequestCancelledInfo); })
                    else
                      AppDeleteOutlineButton(label: s.endLinkAction, borderRadius: 14, onPressed: () async { await _cubit.cancelRequest(widget.doctor.id); if (context.mounted) AppFeedback.showInfo(context, s.careRequestCancelledInfo); }),
                    SizedBox(height: 12.h),
                    AppButton(text: s.sendMessage, variant: AppButtonVariant.outlined, leadingIcon: Icons.mail_outline_rounded, onPressed: () => context.pushNamed(Routes.doctorChat, arguments: widget.doctor)),
                    SizedBox(height: 10.h),
                    Center(
                      child: TextButton.icon(
                        onPressed: () async {
                          final stars = await showDoctorRatingDialog(context, widget.doctor.name);
                          if (stars != null && context.mounted) {
                            await _cubit.rateDoctor(widget.doctor.id, stars);
                            if (context.mounted) AppFeedback.showSuccess(context, s.ratingSubmittedSuccess);
                          }
                        },
                        icon: Icon(Icons.star_outline_rounded, color: AppColors.warningAmber, size: 18.sp),
                        label: Text(s.rateDoctorButton, style: textTheme.labelMedium?.copyWith(fontSize: 12.5.sp, fontWeight: FontWeight.bold, color: colors.brandNavy)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
