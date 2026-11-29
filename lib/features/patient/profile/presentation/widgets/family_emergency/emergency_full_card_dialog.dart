import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/patient/profile/data/emergency_qr_payload_builder.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/family_emergency_cubit.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/family_emergency/emergency_full_card_row.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:qr_flutter/qr_flutter.dart';

Future<void> showEmergencyFullCardDialog(BuildContext context, FamilyEmergencyCubit cubit) {
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.black.withValues(alpha: 0.45),
    builder: (_) => EmergencyFullCardDialog(cubit: cubit),
  );
}

class EmergencyFullCardDialog extends StatelessWidget {
  final FamilyEmergencyCubit cubit;

  const EmergencyFullCardDialog({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final textTheme = context.textTheme;
    final st = cubit.state;
    final divider = Divider(height: 1, color: colors.borderColor.withValues(alpha: 0.5));
    final qrPayload = EmergencyQrPayloadBuilder.buildPayload(
      secretToken: st.secretToken,
      patientName: st.patientName,
      bloodType: st.bloodType,
      conditions: st.conditionsText,
      allergy: st.allergy,
      medications: st.medicationsText,
      emergencyContact: st.contactName,
      emergencyPhone: st.phone,
    );

    return Dialog(
      backgroundColor: colors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 18.h),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => context.pop(),
                    borderRadius: BorderRadius.circular(10.r),
                    child: Container(
                      width: 34.r,
                      height: 34.r,
                      decoration: BoxDecoration(color: colors.inputBackground, borderRadius: BorderRadius.circular(10.r)),
                      alignment: Alignment.center,
                      child: Icon(Icons.close_rounded, size: 18.sp, color: colors.primaryText),
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border_rounded, color: colors.brandNavy, size: 20.sp),
                        SizedBox(width: 6.w),
                        RichText(
                          text: TextSpan(
                            style: textTheme.titleMedium?.copyWith(fontSize: 17.sp, fontWeight: FontWeight.bold, color: colors.brandNavy),
                            children: [
                              const TextSpan(text: 'Haya'),
                              TextSpan(text: 'Care', style: textTheme.titleMedium?.copyWith(fontSize: 17.sp, fontWeight: FontWeight.bold, color: AppColors.orangeBadge)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 34.r),
                ],
              ),
              SizedBox(height: 18.h),
              Container(
                width: 158.r,
                height: 158.r,
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.splashBackground, width: 2.5),
                ),
                alignment: Alignment.center,
                child: st.consentEnabled
                    ? QrImageView(
                        data: qrPayload,
                        version: QrVersions.auto,
                        size: 138.r,
                        eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.splashBackground),
                        dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.splashBackground),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock_outline_rounded, size: 34.r, color: colors.secondaryText),
                          SizedBox(height: 6.h),
                          Text(s.emergencyQrDisabledMsg, textAlign: TextAlign.center, style: textTheme.labelSmall?.copyWith(fontSize: 10.sp, color: colors.secondaryText)),
                        ],
                      ),
              ),
              SizedBox(height: 14.h),
              Text(st.patientName, style: textTheme.titleLarge?.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold, color: colors.brandNavy)),
              SizedBox(height: 6.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
                decoration: BoxDecoration(color: colors.redSurface, borderRadius: BorderRadius.circular(10.r)),
                child: Text(st.bloodType, style: textTheme.labelMedium?.copyWith(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.heartRateRed)),
              ),
              SizedBox(height: 14.h),
              EmergencyFullCardRow(label: s.conditionsShortLabel, value: st.conditionsText),
              divider,
              EmergencyFullCardRow(label: s.allergiesTitle, value: st.allergy),
              divider,
              EmergencyFullCardRow(label: s.medicationsShortLabel, value: st.medicationsText),
              divider,
              EmergencyFullCardRow(label: s.emergencyShortLabel, value: '${st.contactName}\n${st.phone}', isLtrValue: true),
              SizedBox(height: 14.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline_rounded, size: 13.sp, color: colors.secondaryText),
                  SizedBox(width: 5.w),
                  Flexible(
                    child: Text(s.fullCardDisclaimer, textAlign: TextAlign.center, style: textTheme.labelSmall?.copyWith(fontSize: 10.sp, color: colors.secondaryText)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
