import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/core/routing/routes.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/app_button.dart';
import 'package:haya_care/core/widgets/app_delete_outline_button.dart';
import 'package:haya_care/core/widgets/tap_scale_widget.dart';
import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';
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
  DoctorCareStatus _status = DoctorCareStatus.none;
  bool _shareData = false;
  LocalUser? _patient;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final patient = await LocalAuthStore.getCurrentUser();
    if (patient == null) return;
    final reqs = await LocalCareBridge.getAllRequests();
    final match = reqs.where((r) => r.patientId == patient.id && r.doctorId == widget.doctor.id).toList();
    if (!mounted) return;
    setState(() {
      _patient = patient;
      if (match.isNotEmpty) {
        _shareData = match.first.shareHealthData;
        _status = switch (match.first.status) { 'accepted' => DoctorCareStatus.active, 'pending' => DoctorCareStatus.pending, _ => DoctorCareStatus.none };
      }
    });
  }

  Future<void> _toggleShare(bool value) async {
    setState(() => _shareData = value);
    final patient = _patient ?? await LocalAuthStore.getCurrentUser();
    if (patient != null && _status != DoctorCareStatus.none) {
      await LocalCareBridge.updateShareHealthData(patientId: patient.id, doctorId: widget.doctor.id, shareHealthData: value);
    }
  }

  Future<void> _sendRequest(S s) async {
    final patient = _patient ?? await LocalAuthStore.getCurrentUser();
    if (patient == null) return;
    final docs = await LocalAuthStore.getAvailableDoctors();
    final docUser = docs.where((d) => d.id == widget.doctor.id).firstOrNull;
    if (docUser == null) return;
    await LocalCareBridge.sendRequest(patient: patient, doctor: docUser, shareHealthData: _shareData);
    if (!mounted) return;
    setState(() => _status = DoctorCareStatus.pending);
    AppFeedback.showSuccess(context, s.followUpRequestedMsg(widget.doctor.name));
  }

  Future<void> _cancelRequest(S s) async {
    final patient = _patient ?? await LocalAuthStore.getCurrentUser();
    if (patient == null) return;
    await LocalCareBridge.cancelRequest(patientId: patient.id, doctorId: widget.doctor.id);
    if (!mounted) return;
    setState(() => _status = DoctorCareStatus.none);
    AppFeedback.showInfo(context, s.careRequestCancelledInfo);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;
    final (statusLabel, statusColor, statusBg) = switch (_status) {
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
                DoctorProfileSummaryCard(doctor: widget.doctor),
                SizedBox(height: 14.h),
                DoctorProfileInfoCards(doctor: widget.doctor),
                SizedBox(height: 12.h),
                SwitchListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                  value: _shareData, activeThumbColor: AppColors.orangeBadge, onChanged: _toggleShare,
                  title: Text(s.shareHealthDataOption, style: textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                  subtitle: Text(s.shareHealthDataOptionSub, style: textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
                ),
                SizedBox(height: 12.h),
                if (_status == DoctorCareStatus.none) AppButton(text: s.requestFollowUp, leadingIcon: Icons.medical_information_outlined, onPressed: () => _sendRequest(s))
                else if (_status == DoctorCareStatus.pending) AppDeleteOutlineButton(label: s.cancelCareRequestButton, borderRadius: 14, onPressed: () => _cancelRequest(s))
                else AppDeleteOutlineButton(label: s.endLinkAction, borderRadius: 14, onPressed: () => _cancelRequest(s)),
                SizedBox(height: 12.h),
                AppButton(text: s.sendMessage, variant: AppButtonVariant.outlined, leadingIcon: Icons.mail_outline_rounded, onPressed: () => context.pushNamed(Routes.doctorChat, arguments: widget.doctor)),
                SizedBox(height: 10.h),
                Center(
                  child: TextButton.icon(
                    onPressed: () async {
                      final stars = await showDoctorRatingDialog(context, widget.doctor.name);
                      if (stars != null && context.mounted) AppFeedback.showSuccess(context, s.ratingSubmittedSuccess);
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
  }
}
