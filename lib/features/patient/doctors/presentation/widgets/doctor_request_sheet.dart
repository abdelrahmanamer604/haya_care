import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/local_store/local_care_models.dart';
import 'package:haya_care/core/routing/routes.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/widgets/app_button.dart';
import 'package:haya_care/core/widgets/app_delete_outline_button.dart';
import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/patient_doctors_cubit.dart';
import 'package:haya_care/l10n/app_localizations.dart';

Future<void> showDoctorRequestSheet(
  BuildContext context, {
  required DoctorModel doctor,
  required CareRequestRecord? existingRequest,
  required PatientDoctorsCubit cubit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    builder: (_) => _DoctorRequestSheet(doctor: doctor, existingRequest: existingRequest, cubit: cubit),
  );
}

class _DoctorRequestSheet extends StatefulWidget {
  final DoctorModel doctor;
  final CareRequestRecord? existingRequest;
  final PatientDoctorsCubit cubit;
  const _DoctorRequestSheet({required this.doctor, required this.existingRequest, required this.cubit});

  @override
  State<_DoctorRequestSheet> createState() => _DoctorRequestSheetState();
}

class _DoctorRequestSheetState extends State<_DoctorRequestSheet> {
  late bool _shareData;

  @override
  void initState() {
    super.initState();
    _shareData = widget.existingRequest?.shareHealthData ?? true;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;
    final status = widget.existingRequest?.status;

    return Container(
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 28.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40.w, height: 4.h, decoration: BoxDecoration(color: colors.borderColor, borderRadius: BorderRadius.circular(4.r)))),
          SizedBox(height: 16.h),
          Text(widget.doctor.name, style: textTheme.headlineMedium?.copyWith(fontSize: 20.sp, fontWeight: FontWeight.bold, color: colors.brandNavy)),
          SizedBox(height: 4.h),
          Text(widget.doctor.specialty, style: textTheme.bodySmall?.copyWith(fontSize: 13.sp, color: colors.secondaryText)),
          SizedBox(height: 16.h),
          if (status == 'pending' || status == 'accepted') ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(color: status == 'accepted' ? colors.greenSurface : colors.orangeSurface, borderRadius: BorderRadius.circular(12.r)),
              child: Text(
                status == 'accepted' ? s.careRequestAcceptedBadge : s.careRequestPendingBadge,
                style: textTheme.labelMedium?.copyWith(color: status == 'accepted' ? AppColors.successGreen : AppColors.orangeBadge, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 14.h),
          ],
          if (status == null || status == 'declined') ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _shareData,
              activeThumbColor: AppColors.orangeBadge,
              onChanged: (v) => setState(() => _shareData = v),
              title: Text(s.shareHealthDataOption, style: textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
              subtitle: Text(s.shareHealthDataOptionSub, style: textTheme.bodySmall?.copyWith(color: colors.secondaryText)),
            ),
            SizedBox(height: 16.h),
            AppButton(
              text: s.sendCareRequestButton,
              leadingIcon: Icons.send_rounded,
              onPressed: () async {
                await widget.cubit.sendCareRequest(widget.doctor, shareHealthData: _shareData);
                if (!context.mounted) return;
                Navigator.of(context).pop();
                AppFeedback.showSuccess(context, s.careRequestSentSuccess(widget.doctor.name));
              },
            ),
          ] else if (status == 'pending') ...[
            AppDeleteOutlineButton(
              label: s.cancelCareRequestButton,
              borderRadius: 14,
              onPressed: () async {
                await widget.cubit.cancelCareRequest(widget.doctor.id);
                if (!context.mounted) return;
                Navigator.of(context).pop();
                AppFeedback.showInfo(context, s.careRequestCancelledInfo);
              },
            ),
          ] else ...[
            AppButton(
              text: s.messagesTitle,
              leadingIcon: Icons.chat_bubble_outline_rounded,
              onPressed: () {
                Navigator.of(context).pop();
                context.pushNamed(Routes.doctorChat, arguments: widget.doctor);
              },
            ),
          ],
        ],
      ),
    );
  }
}
