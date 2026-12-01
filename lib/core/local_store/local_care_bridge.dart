import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:haya_care/core/local_store/local_admin_config.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_care_models.dart';
import 'package:haya_care/core/local_store/local_doctor_notifications_store.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalCareBridge {
  LocalCareBridge._();

  static const _requestsKey = 'hc_care_requests_v1';
  static const _chatsKey = 'hc_care_chats_v1';
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static Future<List<CareRequestRecord>> getAllRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_requestsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => CareRequestRecord.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  static Future<void> _saveRequests(List<CareRequestRecord> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_requestsKey, jsonEncode(items.map((e) => e.toJson()).toList()));
    revision.value++;
  }

  static Future<void> sendRequest({
    required LocalUser patient,
    required LocalUser doctor,
    required bool shareHealthData,
  }) async {
    final all = await getAllRequests();
    all.removeWhere((r) => r.patientId == patient.id && r.doctorId == doctor.id);
    all.insert(
      0,
      CareRequestRecord(
        id: 'req_${DateTime.now().millisecondsSinceEpoch}',
        patientId: patient.id, patientName: patient.fullName,
        patientEmail: patient.email, patientPhone: patient.phone,
        doctorId: doctor.id, doctorName: doctor.fullName,
        doctorSpecialty: doctor.specialty, shareHealthData: shareHealthData,
        status: 'pending', createdAtIso: DateTime.now().toIso8601String(),
      ),
    );
    await _saveRequests(all);
    await LocalDoctorNotificationsStore.add(doctor.id, {
      'id': 'dn_${DateTime.now().microsecondsSinceEpoch}',
      'type': 'careRequest', 'patientName': patient.fullName,
      'timestampIso': DateTime.now().toIso8601String(), 'isUnread': true,
    });
  }

  static Future<void> cancelRequest({required String patientId, required String doctorId}) async {
    final all = await getAllRequests();
    all.removeWhere((r) => r.patientId == patientId && r.doctorId == doctorId);
    await _saveRequests(all);
  }

  static Future<void> updateShareHealthData({
    required String patientId,
    required String doctorId,
    required bool shareHealthData,
  }) async {
    final all = await getAllRequests();
    for (var i = 0; i < all.length; i++) {
      if (all[i].patientId == patientId && all[i].doctorId == doctorId) {
        all[i] = all[i].copyWith(shareHealthData: shareHealthData);
      }
    }
    await _saveRequests(all);
  }

  static Future<void> updateAllPatientShare({required String patientId, required bool shareHealthData}) async {
    final all = await getAllRequests();
    for (var i = 0; i < all.length; i++) {
      if (all[i].patientId == patientId) all[i] = all[i].copyWith(shareHealthData: shareHealthData);
    }
    await _saveRequests(all);
  }

  static Future<void> respondToRequest({required String requestId, required bool accept}) async {
    final all = await getAllRequests();
    final idx = all.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = all[idx];
    all[idx] = req.copyWith(status: accept ? 'accepted' : 'declined');
    await _saveRequests(all);
    await LocalPatientDataStore.addPatientNotification(req.patientId, {
      'id': 'notif_${DateTime.now().millisecondsSinceEpoch}',
      'doctorName': req.doctorName, 'type': accept ? 'requestAccepted' : 'requestDeclined',
      'timestampIso': DateTime.now().toIso8601String(), 'isUnread': true,
    });
  }

  static Future<List<LocalChatMessage>> getMessages(String patientId, String doctorId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_chatsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => LocalChatMessage.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((m) => m.patientId == patientId && m.doctorId == doctorId)
        .toList();
  }

  static Future<Set<String>> getPatientIdsForDoctorChat(String doctorId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_chatsKey);
    if (raw == null || raw.isEmpty) return {};
    final ids = <String>{};
    for (final e in jsonDecode(raw) as List<dynamic>) {
      final m = Map<String, dynamic>.from(e as Map);
      final pid = m['patientId'] as String? ?? '';
      if (m['doctorId'] == doctorId && pid.isNotEmpty && pid != doctorId) ids.add(pid);
    }
    return ids;
  }

  static Future<void> sendMessage(LocalChatMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_chatsKey);
    final list = raw == null || raw.isEmpty
        ? <Map<String, dynamic>>[]
        : (jsonDecode(raw) as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    list.add(message.toJson());
    await prefs.setString(_chatsKey, jsonEncode(list));
    if (message.senderRole == 'patient') {
      final sender = await LocalAuthStore.getUserById(message.patientId);
      if (message.doctorId == LocalAdminConfig.superAdminId) {
        await LocalPatientDataStore.addPatientNotification(message.doctorId, {'id': 'notif_${DateTime.now().microsecondsSinceEpoch}', 'doctorName': sender?.fullName ?? '', 'type': 'newMessage', 'body': message.text, 'timestampIso': message.timestampIso, 'isUnread': true});
      } else {
        await LocalDoctorNotificationsStore.add(message.doctorId, {'id': 'dn_${DateTime.now().microsecondsSinceEpoch}', 'type': 'patientMessage', 'patientName': sender?.fullName ?? '', 'body': message.text, 'timestampIso': message.timestampIso, 'isUnread': true});
      }
    } else {
      final doc = await LocalAuthStore.getUserById(message.doctorId);
      await LocalPatientDataStore.addPatientNotification(message.patientId, {'id': 'notif_${DateTime.now().microsecondsSinceEpoch}', 'doctorName': doc?.fullName ?? LocalAdminConfig.superAdminName, 'type': 'newMessage', 'body': message.text, 'timestampIso': message.timestampIso, 'isUnread': true});
    }
    revision.value++;
  }

  static Future<void> clearChat(String patientId, String doctorId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_chatsKey);
    if (raw == null || raw.isEmpty) return;
    final list = (jsonDecode(raw) as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).where((m) => !(m['patientId'] == patientId && m['doctorId'] == doctorId)).toList();
    await prefs.setString(_chatsKey, jsonEncode(list));
    revision.value++;
  }
}
