import 'package:flutter/material.dart';

enum MealTimingOption {
  beforeBreakfast,
  afterBreakfast,
  beforeLunch,
  afterLunch,
  beforeDinner,
  afterDinner,
}

class AddMedicationState {
  final TimeOfDay? selectedTime;
  final MealTimingOption? selectedMeal;
  final bool reminderEnabled;

  const AddMedicationState({
    this.selectedTime,
    this.selectedMeal,
    this.reminderEnabled = true,
  });

  AddMedicationState copyWith({
    TimeOfDay? selectedTime,
    bool clearTime = false,
    MealTimingOption? selectedMeal,
    bool clearMeal = false,
    bool? reminderEnabled,
  }) {
    return AddMedicationState(
      selectedTime: clearTime ? null : (selectedTime ?? this.selectedTime),
      selectedMeal: clearMeal ? null : (selectedMeal ?? this.selectedMeal),
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }
}
