import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalPatientDataStore {
  LocalPatientDataStore._();

  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static String _vitalsKey(String uid) => 'hc_vitals_${uid}_v1';
  static String _medsKey(String uid) => 'hc_meds_${uid}_v1';
  static String _recordKey(String uid, String cat) => 'hc_rec_${uid}_${cat}_v1';
  static String _notifsKey(String uid) => 'hc_p_notifs_${uid}_v1';

  static Future<List<Map<String, dynamic>>> loadList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> saveList(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items));
    revision.value++;
  }

  static Future<List<Map<String, dynamic>>> loadVitals(String uid) =>
      loadList(_vitalsKey(uid));

  static Future<void> saveVitals(
    String uid,
    List<Map<String, dynamic>> items,
  ) =>
      saveList(_vitalsKey(uid), items);

  static Future<List<Map<String, dynamic>>> loadMeds(String uid) =>
      loadList(_medsKey(uid));

  static Future<void> saveMeds(
    String uid,
    List<Map<String, dynamic>> items,
  ) =>
      saveList(_medsKey(uid), items);

  static Future<List<String>> loadRecordCategory(
    String uid,
    String category,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recordKey(uid, category)) ?? [];
  }

  static Future<void> saveRecordCategory(
    String uid,
    String category,
    List<String> items,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recordKey(uid, category), items);
  }

  static Future<List<Map<String, dynamic>>> loadPatientNotifications(
    String uid,
  ) =>
      loadList(_notifsKey(uid));

  static Future<void> addPatientNotification(
    String uid,
    Map<String, dynamic> item,
  ) async {
    final list = await loadPatientNotifications(uid);
    list.insert(0, item);
    await saveList(_notifsKey(uid), list);
  }

  static Future<void> savePatientNotifications(
    String uid,
    List<Map<String, dynamic>> items,
  ) =>
      saveList(_notifsKey(uid), items);

  static String _emergencyKey(String uid) => 'hc_emergency_${uid}_v1';
  static String _prefsKey(String uid) => 'hc_prefs_${uid}_v1';

  static Future<Map<String, bool>> loadPrivacyPrefs(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey(uid));
    if (raw == null || raw.isEmpty) {
      return {'reminders': true, 'shareHealthData': false, 'assistantAccess': false};
    }
    final m = jsonDecode(raw) as Map<String, dynamic>;
    return {
      'reminders': m['reminders'] as bool? ?? true,
      'shareHealthData': m['shareHealthData'] as bool? ?? false,
      'assistantAccess': m['assistantAccess'] as bool? ?? false,
    };
  }

  static Future<void> savePrivacyPrefs(String uid, Map<String, bool> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey(uid), jsonEncode(data));
    revision.value++;
  }

  static Future<Map<String, dynamic>> loadEmergencyInfo(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_emergencyKey(uid));
    if (raw == null || raw.isEmpty) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  static Future<void> saveEmergencyInfo(
    String uid,
    Map<String, dynamic> data,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emergencyKey(uid), jsonEncode(data));
    revision.value++;
  }

  static Future<Map<String, int>> loadThresholds(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('hc_thresholds_${uid}_v1');
    if (raw == null || raw.isEmpty) return {'bpMax': 135, 'sugarMax': 140};
    final m = jsonDecode(raw) as Map<String, dynamic>;
    return {'bpMax': m['bpMax'] as int? ?? 135, 'sugarMax': m['sugarMax'] as int? ?? 140};
  }

  static Future<void> saveThresholds(String uid, int bpMax, int sugarMax) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('hc_thresholds_${uid}_v1', jsonEncode({'bpMax': bpMax, 'sugarMax': sugarMax}));
    revision.value++;
  }
}
