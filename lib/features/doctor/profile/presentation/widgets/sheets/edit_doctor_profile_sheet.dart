import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/app_validators.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/profile/data/models/doctor_profile_model.dart';
import 'package:haya_care/features/doctor/profile/presentation/cubit/doctor_profile_cubit.dart';
import 'package:haya_care/l10n/app_localizations.dart';

Future<void> showEditDoctorProfileSheet(BuildContext context, DoctorProfileCubit cubit, DoctorProfileModel profile) {
  final s = S.of(context)!;
  final formKey = GlobalKey<FormState>();
  final specCtrl = TextEditingController(text: profile.specialty == '—' ? '' : profile.specialty);
  final clinicCtrl = TextEditingController(text: profile.clinic == '—' ? '' : profile.clinic);
  final expCtrl = TextEditingController(text: profile.experience == '—' ? '' : profile.experience);
  final bioCtrl = TextEditingController(text: profile.bio == '—' ? '' : profile.bio);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appColors.cardBackground,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, MediaQuery.of(ctx).viewInsets.bottom + 20.h),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.doctorEditProfileTitle, style: context.textTheme.titleMedium?.copyWith(color: context.appColors.brandNavy, fontWeight: FontWeight.bold)),
            SizedBox(height: 12.h),
            TextFormField(controller: specCtrl, validator: (v) => AppValidators.required(v, s), decoration: InputDecoration(labelText: s.doctorSpecialtyLabel)),
            SizedBox(height: 8.h),
            TextFormField(controller: clinicCtrl, validator: (v) => AppValidators.required(v, s), decoration: InputDecoration(labelText: s.doctorClinicLabel)),
            SizedBox(height: 8.h),
            TextFormField(controller: expCtrl, keyboardType: TextInputType.number, validator: (v) => AppValidators.optionalIntRange(v, s, min: 0, max: 70), decoration: InputDecoration(labelText: s.doctorExperienceLabel)),
            SizedBox(height: 8.h),
            TextFormField(controller: bioCtrl, maxLines: 2, decoration: InputDecoration(labelText: s.doctorBioLabel)),
            SizedBox(height: 14.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  cubit.saveProfessionalInfo(specialty: specCtrl.text, clinic: clinicCtrl.text, experience: expCtrl.text, bio: bioCtrl.text);
                  Navigator.of(ctx).pop();
                  AppFeedback.showSuccess(context, s.doctorProfileSavedMsg);
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.splashBackground, foregroundColor: AppColors.white),
                child: Text(s.saveChangesButton, style: context.textTheme.labelMedium?.copyWith(color: AppColors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
