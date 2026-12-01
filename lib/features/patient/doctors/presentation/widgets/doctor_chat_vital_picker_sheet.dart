import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/patient/doctors/presentation/cubit/doctor_chat_cubit.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/data/vital_doctor_alert_helper.dart';
import 'package:haya_care/l10n/app_localizations.dart';

String _statusLabel(S s, VitalStatus status) => switch (status) {
      VitalStatus.normal => s.normalStatus,
      VitalStatus.stable => s.doctorFilterStable,
      VitalStatus.followUp => s.followUpStatus,
      VitalStatus.critical => s.criticalStatus,
    };

Color _statusColor(VitalStatus status) => switch (status) {
      VitalStatus.normal || VitalStatus.stable => AppColors.successGreen,
      VitalStatus.followUp => AppColors.orangeBadge,
      VitalStatus.critical => AppColors.heartRateRed,
    };

Future<void> showDoctorChatVitalPickerSheet({
  required BuildContext context,
  required DoctorChatCubit cubit,
  required VoidCallback onSent,
}) async {
  final s = S.of(context)!;
  final readings = await cubit.loadRecordedVitals();
  if (!context.mounted) return;
  if (readings.isEmpty) {
    AppFeedback.showInfo(context, s.noVitalsToShareMsg);
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.appColors.cardBackground,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
    ),
    builder: (ctx) {
      final colors = ctx.appColors;
      final textTheme = ctx.textTheme;
      return Padding(
        padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 22.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.selectVitalToShareTitle,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.brandNavy,
              ),
            ),
            SizedBox(height: 12.h),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: readings.length > 8 ? 8 : readings.length,
                separatorBuilder: (_, _) => SizedBox(height: 8.h),
                itemBuilder: (_, i) {
                  final r = readings[i];
                  final title = VitalDoctorAlertHelper.labelForCategory(s, r.category);
                  final unit = VitalDoctorAlertHelper.unitForCategory(s, r.category);
                  final stLabel = _statusLabel(s, r.status);
                  final stColor = _statusColor(r.status);
                  return Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14.r),
                      onTap: () async {
                        Navigator.of(ctx).pop();
                        await cubit.sendVitalCard(
                          title: title,
                          value: '${r.value} $unit',
                          status: stLabel,
                          time: r.timeLabel,
                        );
                        onSent();
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
                        decoration: BoxDecoration(
                          color: colors.inputBackground,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.monitor_heart_outlined, color: stColor, size: 20.sp),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title, style: textTheme.labelSmall?.copyWith(color: colors.secondaryText)),
                                  Text('${r.value} $unit', style: textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                              decoration: BoxDecoration(
                                color: stColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(stLabel, style: textTheme.labelSmall?.copyWith(color: stColor, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}
