import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/add_medication_state.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class AddMedicationCubit extends Cubit<AddMedicationState> {
  AddMedicationCubit() : super(const AddMedicationState());

  void setTime(TimeOfDay time) => emit(state.copyWith(selectedTime: time));

  void toggleMeal(MealTimingOption option) {
    if (state.selectedMeal == option) {
      emit(state.copyWith(clearMeal: true));
    } else {
      emit(state.copyWith(selectedMeal: option));
    }
  }

  void setReminder(bool value) => emit(state.copyWith(reminderEnabled: value));

  bool validate(String name, String dosage) =>
      name.trim().isNotEmpty && dosage.trim().isNotEmpty;

  Map<MealTimingOption, String> mealLabels(S s) => {
        MealTimingOption.beforeBreakfast: s.beforeBreakfast,
        MealTimingOption.afterBreakfast: s.afterBreakfast,
        MealTimingOption.beforeLunch: s.beforeLunch,
        MealTimingOption.afterLunch: s.afterLunch,
        MealTimingOption.beforeDinner: s.beforeDinner,
        MealTimingOption.afterDinner: s.afterDinner,
      };

  String buildSchedule({
    required S s,
    required String frequency,
    String? formattedTime,
  }) {
    final parts = <String>[
      if (formattedTime != null && formattedTime.isNotEmpty) formattedTime,
      if (state.selectedMeal != null) mealLabels(s)[state.selectedMeal]!,
      frequency,
    ];
    return parts.join(' · ');
  }
}
