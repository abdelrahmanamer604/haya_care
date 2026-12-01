import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_doctor_notifications_store.dart';
import 'package:haya_care/core/local_store/local_family_bridge.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/features/patient/vitals/data/models/vital_reading_model.dart';
import 'package:haya_care/features/patient/vitals/data/vital_status_evaluator.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class VitalDoctorAlertHelper {
  VitalDoctorAlertHelper._();

  static String labelForCategory(S s, VitalCategory category) =>
      switch (category) {
        VitalCategory.bloodPressure => s.bloodPressure,
        VitalCategory.bloodSugar => s.bloodSugar,
        VitalCategory.weight => s.weight,
        VitalCategory.heartRate => s.heartRate,
        VitalCategory.oxygen => s.oxygenLabel,
        VitalCategory.temperature => s.temperatureLabel,
      };

  static String unitForCategory(S s, VitalCategory category) =>
      switch (category) {
        VitalCategory.bloodPressure => s.bloodPressureUnit,
        VitalCategory.bloodSugar => s.bloodSugarUnit,
        VitalCategory.weight => s.weightUnit,
        VitalCategory.heartRate => s.heartRateUnit,
        VitalCategory.oxygen => s.oxygenUnit,
        VitalCategory.temperature => s.temperatureUnit,
      };

  static Map<String, dynamic> toJson(VitalReadingModel r) => {
        'id': r.id,
        'category': r.category.name,
        'value': r.value,
        'unit': r.unit,
        'timeLabel': r.timeLabel,
        'note': r.note,
        'status': r.status.name,
        'daysAgo': r.daysAgo,
        'timestampIso':
            DateTime.now().subtract(Duration(days: r.daysAgo)).toIso8601String(),
      };

  static VitalReadingModel fromJson(
    Map<String, dynamic> j, {
    required int bpMax,
    required int sugarMax,
  }) {
    final ts = DateTime.tryParse(j['timestampIso'] as String? ?? '');
    final computedDays = ts != null
        ? DateTime.now().difference(ts).inDays
        : (j['daysAgo'] as int? ?? 0);
    final cat = VitalCategory.values.firstWhere(
      (c) => c.name == j['category'],
      orElse: () => VitalCategory.bloodPressure,
    );
    final val = j['value'] as String? ?? '';
    return VitalReadingModel(
      id: j['id'] as String? ?? '',
      category: cat,
      value: val,
      unit: j['unit'] as String? ?? '',
      timeLabel: j['timeLabel'] as String? ?? '',
      note: j['note'] as String? ?? '',
      status: VitalStatusEvaluator.evaluate(
          category: cat, value: val, bpMax: bpMax, sugarMax: sugarMax),
      daysAgo: computedDays,
    );
  }

  static Future<void> notifyIfAbnormal({
    required VitalStatus status,
    required String categoryLabel,
    required String value,
    required String unit,
  }) async {
    if (status != VitalStatus.critical && status != VitalStatus.followUp) {
      return;
    }
    final user = await LocalAuthStore.getCurrentUser();
    if (user == null) return;
    final allReqs = await LocalCareBridge.getAllRequests();
    final accepted = allReqs.where(
      (r) =>
          r.patientId == user.id &&
          r.status == 'accepted' &&
          r.shareHealthData,
    );
    final type =
        status == VitalStatus.critical ? 'criticalReading' : 'followUpReading';
    final nowIso = DateTime.now().toIso8601String();
    for (final req in accepted) {
      await LocalDoctorNotificationsStore.add(req.doctorId, {
        'id': 'dn_${DateTime.now().microsecondsSinceEpoch}',
        'type': type,
        'patientName': user.fullName,
        'body': '${user.fullName}: $categoryLabel $value $unit',
        'timestampIso': nowIso,
        'isUnread': true,
      });
    }
    await LocalPatientDataStore.addPatientNotification(user.id, {
      'id': 'notif_${DateTime.now().microsecondsSinceEpoch}',
      'type': 'abnormalReading',
      'body': '$categoryLabel: $value $unit',
      'timestampIso': nowIso,
      'isUnread': true,
    });
    if (status == VitalStatus.critical) {
      final links = await LocalFamilyBridge.getAllLinks();
      for (final l in links.where((l) => l.patientId == user.id && l.status == 'accepted')) {
        await LocalPatientDataStore.addPatientNotification(l.memberId, {
          'id': 'notif_${DateTime.now().microsecondsSinceEpoch}',
          'type': 'familyUrgentAlert',
          'doctorName': user.fullName,
          'timestampIso': nowIso,
          'isUnread': true,
        });
      }
    }
  }
}
