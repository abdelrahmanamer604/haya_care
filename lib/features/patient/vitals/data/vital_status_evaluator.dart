import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';

class VitalStatusEvaluator {
  VitalStatusEvaluator._();

  static VitalStatus evaluate({
    required VitalCategory category,
    required String value,
    int bpMax = 135,
    int sugarMax = 140,
  }) {
    final trimmed = value.trim();
    switch (category) {
      case VitalCategory.bloodPressure:
        final parts = trimmed.split('/');
        if (parts.length != 2) return VitalStatus.normal;
        final sys = double.tryParse(parts[0].trim()) ?? 120;
        final dia = double.tryParse(parts[1].trim()) ?? 80;
        if (sys >= 160 || dia >= 100 || sys < 85 || dia < 55) {
          return VitalStatus.critical;
        }
        if (sys > bpMax || dia >= 90) return VitalStatus.followUp;
        if (sys >= 120 || dia >= 80) return VitalStatus.stable;
        return VitalStatus.normal;
      case VitalCategory.bloodSugar:
        final val = double.tryParse(trimmed) ?? 100;
        if (val >= 250 || val < 55) return VitalStatus.critical;
        if (val > sugarMax || val < 70) return VitalStatus.followUp;
        if (val >= 110) return VitalStatus.stable;
        return VitalStatus.normal;
      case VitalCategory.heartRate:
        final val = double.tryParse(trimmed) ?? 72;
        if (val > 130 || val < 45) return VitalStatus.critical;
        if (val > 100 || val < 55) return VitalStatus.followUp;
        return VitalStatus.normal;
      case VitalCategory.oxygen:
        final val = double.tryParse(trimmed) ?? 98;
        if (val < 90) return VitalStatus.critical;
        if (val < 95) return VitalStatus.followUp;
        return VitalStatus.normal;
      case VitalCategory.temperature:
        final val = double.tryParse(trimmed) ?? 36.8;
        if (val >= 39.0 || val < 35.0) return VitalStatus.critical;
        if (val >= 37.6 || val < 36.0) return VitalStatus.followUp;
        return VitalStatus.normal;
      case VitalCategory.weight:
        return VitalStatus.stable;
    }
  }
}
