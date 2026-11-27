import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/widgets/app_button.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/family_emergency_cubit.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/medications/add_medication_fields.dart';
import 'package:haya_care/l10n/app_localizations.dart';

Future<void> showEditBloodTypeSheet(BuildContext context, FamilyEmergencyCubit cubit) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    builder: (_) => _EditBloodTypeSheet(cubit: cubit),
  );
}

class _EditBloodTypeSheet extends StatefulWidget {
  final FamilyEmergencyCubit cubit;
  const _EditBloodTypeSheet({required this.cubit});

  @override
  State<_EditBloodTypeSheet> createState() => _EditBloodTypeSheetState();
}

class _EditBloodTypeSheetState extends State<_EditBloodTypeSheet> {
  static const _types = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    final current = widget.cubit.state.bloodType;
    _ctrl = TextEditingController(text: current == '—' ? '' : current);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      decoration: BoxDecoration(color: context.theme.scaffoldBackgroundColor, borderRadius: BorderRadius.vertical(top: Radius.circular(28.r))),
      padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 24.h + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40.w, height: 4.h, decoration: BoxDecoration(color: colors.borderColor, borderRadius: BorderRadius.circular(4.r)))),
          SizedBox(height: 14.h),
          Text(s.bloodTypeLabel, style: context.textTheme.headlineMedium?.copyWith(fontSize: 20.sp, fontWeight: FontWeight.bold, color: colors.brandNavy)),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: _types.map((t) => ChoiceChip(
              label: Text(t),
              selected: _ctrl.text.trim().toUpperCase() == t,
              onSelected: (_) => setState(() => _ctrl.text = t),
            )).toList(),
          ),
          SizedBox(height: 12.h),
          AddMedicationField(label: s.bloodTypeLabel, hint: s.bloodTypeOPlus, controller: _ctrl, textInputAction: TextInputAction.done),
          SizedBox(height: 16.h),
          AppButton(
            text: s.saveChangesButton,
            leadingIcon: Icons.check_rounded,
            onPressed: () async {
              await widget.cubit.saveBloodType(_ctrl.text);
              if (!context.mounted) return;
              Navigator.of(context).pop();
              AppFeedback.showSuccess(context, s.emergencyUpdatedSuccess);
            },
          ),
        ],
      ),
    );
  }
}
