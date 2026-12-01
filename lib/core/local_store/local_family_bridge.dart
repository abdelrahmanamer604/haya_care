import 'dart:convert';
import 'package:haya_care/core/local_store/local_care_bridge.dart';
import 'package:haya_care/core/local_store/local_patient_data_store.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FamilyLinkRecord {
  final String id;
  final String patientId;
  final String patientName;
  final String memberId;
  final String memberName;
  final String memberEmail;
  final String relation;
  final String status; // 'pending' | 'accepted'

  const FamilyLinkRecord({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.memberId,
    required this.memberName,
    required this.memberEmail,
    required this.relation,
    required this.status,
  });

  FamilyLinkRecord copyWith({String? status}) => FamilyLinkRecord(
        id: id,
        patientId: patientId,
        patientName: patientName,
        memberId: memberId,
        memberName: memberName,
        memberEmail: memberEmail,
        relation: relation,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'memberId': memberId,
        'memberName': memberName,
        'memberEmail': memberEmail,
        'relation': relation,
        'status': status,
      };

  factory FamilyLinkRecord.fromJson(Map<String, dynamic> j) => FamilyLinkRecord(
        id: j['id'] as String? ?? '',
        patientId: j['patientId'] as String? ?? '',
        patientName: j['patientName'] as String? ?? '',
        memberId: j['memberId'] as String? ?? '',
        memberName: j['memberName'] as String? ?? '',
        memberEmail: j['memberEmail'] as String? ?? '',
        relation: j['relation'] as String? ?? '',
        status: j['status'] as String? ?? 'pending',
      );
}

class LocalFamilyBridge {
  LocalFamilyBridge._();
  static const _key = 'hc_family_links_v1';

  static Future<List<FamilyLinkRecord>> getAllLinks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => FamilyLinkRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<void> _save(List<FamilyLinkRecord> links) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(links.map((e) => e.toJson()).toList()));
    LocalCareBridge.revision.value++;
  }

  static Future<void> sendInvite({
    required LocalUser patient,
    required LocalUser member,
    required String relation,
  }) async {
    final links = await getAllLinks();
    links.removeWhere((l) => l.patientId == patient.id && l.memberId == member.id);
    links.add(FamilyLinkRecord(
      id: 'fam_${DateTime.now().millisecondsSinceEpoch}',
      patientId: patient.id,
      patientName: patient.fullName,
      memberId: member.id,
      memberName: member.fullName,
      memberEmail: member.email,
      relation: relation.trim(),
      status: 'pending',
    ));
    await _save(links);
    await LocalPatientDataStore.addPatientNotification(member.id, {
      'id': 'fam_inv_${DateTime.now().microsecondsSinceEpoch}',
      'type': 'familyInvite',
      'doctorName': patient.fullName,
      'timestampIso': DateTime.now().toIso8601String(),
      'isUnread': true,
    });
  }

  static Future<void> acceptInvite(String id) async {
    final links = await getAllLinks();
    final idx = links.indexWhere((l) => l.id == id);
    if (idx != -1) {
      links[idx] = links[idx].copyWith(status: 'accepted');
      await _save(links);
    }
  }

  static Future<void> removeLink(String id) async {
    final links = await getAllLinks();
    links.removeWhere((l) => l.id == id);
    await _save(links);
  }
}
