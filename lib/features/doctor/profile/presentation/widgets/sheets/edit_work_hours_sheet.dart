import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/app_validators.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/profile/presentation/cubit/doctor_profile_cubit.dart';
import 'package:haya_care/l10n/app_localizations.dart';

Future<void> showEditWorkHoursSheet(
  BuildContext context,
  DoctorProfileCubit cubit,
  List<Map<String, String>> initialSlots,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appColors.cardBackground,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
    builder: (ctx) => _EditWorkHoursContent(cubit: cubit, initialSlots: initialSlots, parentContext: context),
  );
}

class _EditWorkHoursContent extends StatefulWidget {
  final DoctorProfileCubit cubit;
  final List<Map<String, String>> initialSlots;
  final BuildContext parentContext;

  const _EditWorkHoursContent({
    required this.cubit,
    required this.initialSlots,
    required this.parentContext,
  });

  @override
  State<_EditWorkHoursContent> createState() => _EditWorkHoursContentState();
}

class _EditWorkHoursContentState extends State<_EditWorkHoursContent> {
  final _slotFormKey = GlobalKey<FormState>();
  late final List<Map<String, String>> _slots;
  final _dayCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _slots = widget.initialSlots.map((e) => Map<String, String>.from(e)).toList();
  }

  @override
  void dispose() {
    _dayCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  void _addSlot({bool validateForm = true}) {
    if (validateForm && !(_slotFormKey.currentState?.validate() ?? false)) return;
    final day = _dayCtrl.text.trim();
    final time = _timeCtrl.text.trim();
    if (day.isEmpty || time.isEmpty) return;
    setState(() {
      _slots.add({'day': day, 'time': time});
      _dayCtrl.clear();
      _timeCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, MediaQuery.of(context).viewInsets.bottom + 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.editWorkHoursTitle, style: context.textTheme.titleMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          SizedBox(height: 12.h),
          for (int i = 0; i < _slots.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 6.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_slots[i]['day']} · ${_slots[i]['time']}',
                      style: context.textTheme.bodySmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded, size: 18.sp, color: AppColors.heartRateRed),
                    onPressed: () => setState(() => _slots.removeAt(i)),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
          Form(
            key: _slotFormKey,
            child: Column(
              children: [
                TextFormField(controller: _dayCtrl, validator: (v) => AppValidators.required(v, s), decoration: InputDecoration(labelText: s.workDayLabel)),
                SizedBox(height: 8.h),
                TextFormField(controller: _timeCtrl, validator: (v) => AppValidators.required(v, s), decoration: InputDecoration(labelText: s.workTimeLabel)),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () => _addSlot(),
              icon: Icon(Icons.add_rounded, size: 18.sp, color: AppColors.splashBackground),
              label: Text(s.addSlotButton, style: context.textTheme.labelMedium?.copyWith(color: AppColors.splashBackground, fontWeight: FontWeight.bold)),
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                _addSlot(validateForm: false);
                widget.cubit.saveWorkSlots(_slots);
                Navigator.of(context).pop();
                AppFeedback.showSuccess(widget.parentContext, s.workHoursSavedMsg);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.splashBackground, foregroundColor: AppColors.white),
              child: Text(s.saveChangesButton, style: context.textTheme.labelMedium?.copyWith(color: AppColors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
