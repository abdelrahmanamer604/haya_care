import 'package:haya_care/core/local_store/local_care_models.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/data/vital_status_evaluator.dart';
import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class DoctorPatientTriageHelper {
  DoctorPatientTriageHelper._();

  static Future<DoctorPatientModel> buildPatient({
    required CareRequestRecord req,
    required String doctorName,
    required S s,
  }) async {
    final th = await LocalPatientDataStore.loadThresholds(req.patientId);
    final bpMax = th['bpMax'] ?? 135;
    final sugarMax = th['sugarMax'] ?? 140;
    final readings = <DoctorPatientReading>[];
    var hasCritical = false;
    var hasFollowUp = false;
    var latestReadingAgeDays = 0;

    if (req.shareHealthData) {
      final raw = await LocalPatientDataStore.loadVitals(req.patientId);
      if (raw.isEmpty) {
        final created = DateTime.tryParse(req.createdAtIso);
        if (created != null) {
          latestReadingAgeDays = DateTime.now().difference(created).inDays;
        }
      } else {
        final firstMs = int.tryParse(raw.first['id'] as String? ?? '');
        final firstDt = firstMs != null
            ? DateTime.fromMillisecondsSinceEpoch(firstMs)
            : DateTime.tryParse(raw.first['timestampIso'] as String? ?? '');
        if (firstDt != null) {
          latestReadingAgeDays = DateTime.now().difference(firstDt).inDays;
        }
      }
      for (final r in raw) {
        final cat = VitalCategory.values.firstWhere(
          (c) => c.name == r['category'],
          orElse: () => VitalCategory.bloodPressure,
        );
        final value = r['value'] as String? ?? '';
        final status = VitalStatusEvaluator.evaluate(
          category: cat,
          value: value,
          bpMax: bpMax,
          sugarMax: sugarMax,
        );
        if (status == VitalStatus.critical) hasCritical = true;
        if (status == VitalStatus.followUp) hasFollowUp = true;

        final ms = int.tryParse(r['id'] as String? ?? '');
        final timeAgo = ms != null
            ? DateFormat('h:mm a · d MMM', s.localeName)
                .format(DateTime.fromMillisecondsSinceEpoch(ms))
            : (r['timeLabel'] as String? ?? s.justNow);

        readings.add(DoctorPatientReading(
          label: _categoryLabel(s, cat),
          value: value,
          unit: _unitLabel(s, cat),
          timeAgo: timeAgo,
          isAbnormal:
              status == VitalStatus.critical || status == VitalStatus.followUp,
        ));
      }
    }

    final silent3Days = req.shareHealthData && latestReadingAgeDays >= 3;
    final priority = !req.shareHealthData
        ? DoctorPatientPriority.restricted
        : hasCritical
            ? DoctorPatientPriority.high
            : (hasFollowUp || silent3Days)
                ? DoctorPatientPriority.medium
                : DoctorPatientPriority.normal;

    final statusHint = !req.shareHealthData
        ? s.patientDataNotShared
        : hasCritical
            ? s.criticalStatus
            : hasFollowUp
                ? s.followUpStatus
                : silent3Days
                    ? s.doctorSilent3DaysHint
                    : s.doctorFilterStable;

    final summary = req.shareHealthData
        ? (readings.isNotEmpty
            ? '${readings.first.value} ${readings.first.unit}'
            : s.patientDataSharedLabel)
        : s.patientDataNotShared;

    return DoctorPatientModel(
      id: req.patientId,
      initials: _initials(req.patientName),
      name: req.patientName,
      summary: summary,
      statusHint: statusHint,
      priority: priority,
      hasConsented: req.shareHealthData,
      bpMaxThreshold: bpMax,
      sugarMaxThreshold: sugarMax,
      thresholdSetBy: doctorName,
      readings: readings,
    );
  }

  static String initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts.isNotEmpty
        ? parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase()
        : 'P';
  }

  static String _initials(String name) => initials(name);

  static String _categoryLabel(S s, VitalCategory c) => switch (c) {
        VitalCategory.bloodPressure => s.bloodPressure,
        VitalCategory.bloodSugar => s.bloodSugar,
        VitalCategory.weight => s.weight,
        VitalCategory.heartRate => s.heartRate,
        VitalCategory.oxygen => s.oxygenLabel,
        VitalCategory.temperature => s.temperatureLabel,
      };

  static String _unitLabel(S s, VitalCategory c) => switch (c) {
        VitalCategory.bloodPressure => s.bloodPressureUnit,
        VitalCategory.bloodSugar => s.bloodSugarUnit,
        VitalCategory.weight => s.weightUnit,
        VitalCategory.heartRate => s.heartRateUnit,
        VitalCategory.oxygen => s.oxygenUnit,
        VitalCategory.temperature => s.temperatureUnit,
      };
}
