import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:haya_care/core/local_store/local_admin_config.dart';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalChatReadStore {
  LocalChatReadStore._();

  static const _key = 'hc_chat_read_v1';
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static Future<Map<String, String>> _loadMap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, '$v'));
  }

  static String _entryKey(String patientId, String doctorId, String role) =>
      '${patientId}_${doctorId}_$role';

  static Future<void> markRead(
    String patientId,
    String doctorId,
    String readerRole,
  ) async {
    final map = await _loadMap();
    map[_entryKey(patientId, doctorId, readerRole)] =
        DateTime.now().toIso8601String();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(map));
    revision.value++;
  }

  static Future<DateTime?> getPeerLastRead({
    required String patientId,
    required String doctorId,
    required String peerRole,
  }) async {
    final map = await _loadMap();
    return DateTime.tryParse(
      map[_entryKey(patientId, doctorId, peerRole)] ?? '',
    );
  }

  static Future<int> getUnreadForThread({
    required String patientId,
    required String doctorId,
    required String readerRole,
  }) async {
    final map = await _loadMap();
    final lastRead = DateTime.tryParse(
      map[_entryKey(patientId, doctorId, readerRole)] ?? '',
    );
    final msgs = await LocalCareBridge.getMessages(patientId, doctorId);
    return msgs.where((m) {
      if (m.senderRole == readerRole) return false;
      if (lastRead == null) return true;
      final dt = DateTime.tryParse(m.timestampIso);
      return dt != null && dt.isAfter(lastRead);
    }).length;
  }

  static Future<int> getTotalUnreadForPatient(String patientId) async {
    final reqs = await LocalCareBridge.getAllRequests();
    final accepted = reqs.where(
      (r) => r.patientId == patientId && r.status == 'accepted',
    );
    var total = 0;
    final checkedDocIds = <String>{};
    for (final r in accepted) {
      checkedDocIds.add(r.doctorId);
      total += await getUnreadForThread(
        patientId: patientId,
        doctorId: r.doctorId,
        readerRole: 'patient',
      );
    }
    if (patientId != LocalAdminConfig.superAdminId &&
        !checkedDocIds.contains(LocalAdminConfig.superAdminId)) {
      total += await getUnreadForThread(
        patientId: patientId,
        doctorId: LocalAdminConfig.superAdminId,
        readerRole: 'patient',
      );
    }
    if (patientId == LocalAdminConfig.superAdminId) {
      final pids = await LocalCareBridge.getPatientIdsForDoctorChat(patientId);
      for (final pid in pids) {
        total += await getUnreadForThread(
          patientId: pid,
          doctorId: patientId,
          readerRole: 'doctor',
        );
      }
    }
    return total;
  }
}
