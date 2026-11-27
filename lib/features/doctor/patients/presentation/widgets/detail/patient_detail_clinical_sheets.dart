import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/app_validators.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/features/doctor/patients/presentation/cubit/doctor_patients_cubit.dart';
import 'package:haya_care/l10n/app_localizations.dart';

Future<void> showAddPrescriptionSheet(BuildContext context, DoctorPatientsCubit cubit, DoctorPatientModel patient) {
  final s = S.of(context)!;
  final formKey = GlobalKey<FormState>();
  final medCtrl = TextEditingController();
  final instCtrl = TextEditingController();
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
            Text(s.doctorAddPrescriptionBtn, style: context.textTheme.titleMedium?.copyWith(color: context.appColors.brandNavy, fontWeight: FontWeight.bold)),
            SizedBox(height: 12.h),
            TextFormField(controller: medCtrl, validator: (v) => AppValidators.required(v, s), decoration: InputDecoration(hintText: s.doctorPrescriptionNameHint)),
            SizedBox(height: 10.h),
            TextFormField(controller: instCtrl, validator: (v) => AppValidators.required(v, s), decoration: InputDecoration(hintText: s.doctorPrescriptionInstHint)),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  cubit.addPrescription(patient.id, DoctorPrescriptionItem(medication: medCtrl.text.trim(), instructions: instCtrl.text.trim(), prescribedBy: s.doctorDemoName, dateLabel: DateFormat('h:mm a · d MMM', s.localeName).format(DateTime.now())));
                  Navigator.of(ctx).pop();
                  AppFeedback.showSuccess(context, s.doctorActionAttributedMsg);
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

Future<void> showDoctorThresholdsSheet(BuildContext context, DoctorPatientsCubit cubit, DoctorPatientModel patient) {
  final s = S.of(context)!;
  final formKey = GlobalKey<FormState>();
  final bpCtrl = TextEditingController(text: '${patient.bpMaxThreshold}');
  final sugarCtrl = TextEditingController(text: '${patient.sugarMaxThreshold}');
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
            Text(s.doctorSetThresholdsBtn, style: context.textTheme.titleMedium?.copyWith(color: context.appColors.brandNavy, fontWeight: FontWeight.bold)),
            SizedBox(height: 12.h),
            TextFormField(controller: bpCtrl, keyboardType: TextInputType.number, validator: (v) => AppValidators.intRange(v, s, min: 80, max: 250), decoration: InputDecoration(labelText: s.maxBpThresholdLabel)),
            SizedBox(height: 10.h),
            TextFormField(controller: sugarCtrl, keyboardType: TextInputType.number, validator: (v) => AppValidators.intRange(v, s, min: 70, max: 500), decoration: InputDecoration(labelText: s.maxSugarThresholdLabel)),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  cubit.updateThresholds(patient.id, int.parse(bpCtrl.text.trim()), int.parse(sugarCtrl.text.trim()));
                  Navigator.of(ctx).pop();
                  AppFeedback.showSuccess(context, s.doctorActionAttributedMsg);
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

Future<void> showPrivateNoteSheet(BuildContext context, DoctorPatientsCubit cubit, DoctorPatientModel patient) {
  final s = S.of(context)!;
  final formKey = GlobalKey<FormState>();
  final noteCtrl = TextEditingController();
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
            Text(s.doctorPrivateNotesBtn, style: context.textTheme.titleMedium?.copyWith(color: context.appColors.brandNavy, fontWeight: FontWeight.bold)),
            SizedBox(height: 12.h),
            TextFormField(controller: noteCtrl, maxLines: 3, validator: (v) => AppValidators.required(v, s), decoration: InputDecoration(hintText: s.doctorPrivateNoteHint)),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  cubit.addPrivateNote(patient.id, noteCtrl.text.trim());
                  Navigator.of(ctx).pop();
                  AppFeedback.showSuccess(context, s.doctorPrivateNoteSavedMsg);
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
