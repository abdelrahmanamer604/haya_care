import 'package:flutter/material.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/theme/app_theme.dart';
import 'package:haya_care/features/patient/data/models/vital_item_model.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

VitalItemModel mapReadingToVitalItem({
  required S s,
  required AppThemeColors colors,
  required VitalCategory category,
  required VitalReadingModel reading,
  VoidCallback? onTap,
}) {
  final (label, unit, icon, color, bg) = switch (category) {
    VitalCategory.bloodPressure => (s.bloodPressure, s.bloodPressureUnit, Icons.monitor_heart_outlined, AppColors.orangeBadge, colors.orangeSurface),
    VitalCategory.bloodSugar => (s.bloodSugar, s.bloodSugarUnit, Icons.water_drop_outlined, colors.brandNavy, colors.navySurface),
    VitalCategory.weight => (s.weight, s.weightUnit, Icons.person_outline_rounded, AppColors.successGreen, colors.greenSurface),
    VitalCategory.heartRate => (s.heartRate, s.heartRateUnit, Icons.favorite_border_rounded, AppColors.heartRateRed, colors.redSurface),
    VitalCategory.oxygen => (s.oxygenLabel, s.oxygenUnit, Icons.air_rounded, AppColors.primaryBlue, colors.navySurface),
    VitalCategory.temperature => (s.temperatureLabel, s.temperatureUnit, Icons.thermostat_rounded, AppColors.warningAmber, colors.orangeSurface),
  };
  final ms = int.tryParse(reading.id);
  final localizedTime = ms != null
      ? DateFormat('h:mm a · d MMM', s.localeName).format(DateTime.fromMillisecondsSinceEpoch(ms))
      : reading.timeLabel;
  return VitalItemModel(
    label: label,
    value: reading.value,
    unit: unit,
    timestamp: localizedTime,
    icon: icon,
    iconColor: color,
    iconBgColor: bg,
    status: reading.status,
    onTap: onTap,
  );
}
