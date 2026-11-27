class CareRequestRecord {
  final String id;
  final String patientId;
  final String patientName;
  final String patientEmail;
  final String patientPhone;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final bool shareHealthData;
  final String status; // 'pending' | 'accepted' | 'declined'
  final String createdAtIso;

  const CareRequestRecord({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientEmail,
    required this.patientPhone,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.shareHealthData,
    required this.status,
    required this.createdAtIso,
  });

  CareRequestRecord copyWith({
    bool? shareHealthData,
    String? status,
  }) {
    return CareRequestRecord(
      id: id,
      patientId: patientId,
      patientName: patientName,
      patientEmail: patientEmail,
      patientPhone: patientPhone,
      doctorId: doctorId,
      doctorName: doctorName,
      doctorSpecialty: doctorSpecialty,
      shareHealthData: shareHealthData ?? this.shareHealthData,
      status: status ?? this.status,
      createdAtIso: createdAtIso,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'patientEmail': patientEmail,
        'patientPhone': patientPhone,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'doctorSpecialty': doctorSpecialty,
        'shareHealthData': shareHealthData,
        'status': status,
        'createdAtIso': createdAtIso,
      };

  factory CareRequestRecord.fromJson(Map<String, dynamic> json) =>
      CareRequestRecord(
        id: json['id'] as String? ?? '',
        patientId: json['patientId'] as String? ?? '',
        patientName: json['patientName'] as String? ?? '',
        patientEmail: json['patientEmail'] as String? ?? '',
        patientPhone: json['patientPhone'] as String? ?? '',
        doctorId: json['doctorId'] as String? ?? '',
        doctorName: json['doctorName'] as String? ?? '',
        doctorSpecialty: json['doctorSpecialty'] as String? ?? '',
        shareHealthData: json['shareHealthData'] as bool? ?? false,
        status: json['status'] as String? ?? 'pending',
        createdAtIso: json['createdAtIso'] as String? ?? '',
      );
}

class LocalChatMessage {
  final String id;
  final String patientId;
  final String doctorId;
  final String senderRole; // 'patient' | 'doctor'
  final String text;
  final String timestampIso;
  final String? replyToText;

  const LocalChatMessage({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.senderRole,
    required this.text,
    required this.timestampIso,
    this.replyToText,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'doctorId': doctorId,
        'senderRole': senderRole,
        'text': text,
        'timestampIso': timestampIso,
        'replyToText': replyToText,
      };

  factory LocalChatMessage.fromJson(Map<String, dynamic> json) =>
      LocalChatMessage(
        id: json['id'] as String? ?? '',
        patientId: json['patientId'] as String? ?? '',
        doctorId: json['doctorId'] as String? ?? '',
        senderRole: json['senderRole'] as String? ?? 'patient',
        text: json['text'] as String? ?? '',
        timestampIso: json['timestampIso'] as String? ?? '',
        replyToText: json['replyToText'] as String?,
      );
}
