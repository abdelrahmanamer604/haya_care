import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalDoctorNotificationsStore {
  LocalDoctorNotificationsStore._();

  static final ValueNotifier<int> revision = ValueNotifier<int>(0);
  static String _key(String doctorId) => 'hc_d_notifs_${doctorId}_v1';

  static Future<List<Map<String, dynamic>>> load(String doctorId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(doctorId));
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> save(
    String doctorId,
    List<Map<String, dynamic>> items,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(doctorId), jsonEncode(items));
    revision.value++;
  }

  static Future<void> add(String doctorId, Map<String, dynamic> item) async {
    final list = await load(doctorId);
    list.insert(0, item);
    await save(doctorId, list);
  }
}
