import 'dart:convert';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalRatingsStore {
  LocalRatingsStore._();
  static const _ratingsKey = 'hc_doctor_ratings_v1';

  static Future<void> saveDoctorRating(String doctorId, String patientId, int stars) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ratingsKey);
    final map = raw == null || raw.isEmpty ? <String, dynamic>{} : Map<String, dynamic>.from(jsonDecode(raw) as Map);
    final docMap = Map<String, dynamic>.from((map[doctorId] as Map?) ?? {});
    docMap[patientId] = stars;
    map[doctorId] = docMap;
    await prefs.setString(_ratingsKey, jsonEncode(map));
    LocalCareBridge.revision.value++;
  }

  static Future<double> getDoctorAverageRating(String doctorId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ratingsKey);
    if (raw == null || raw.isEmpty) return 0.0;
    final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    final docMap = map[doctorId] as Map?;
    if (docMap == null || docMap.isEmpty) return 0.0;
    final vals = docMap.values.map((v) => (v as num).toDouble()).toList();
    return vals.reduce((a, b) => a + b) / vals.length;
  }
}
