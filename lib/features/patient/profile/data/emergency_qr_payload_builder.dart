class EmergencyQrPayloadBuilder {
  EmergencyQrPayloadBuilder._();

  static const String baseEmergencyUrl = 'https://hayacare.app/e';

  static String buildPublicUrl(String secretToken) =>
      '$baseEmergencyUrl/$secretToken';

  static String buildPayload({
    required String secretToken,
    required String patientName,
    required String bloodType,
    required String conditions,
    required String allergy,
    required String medications,
    required String emergencyContact,
    required String emergencyPhone,
  }) {
    final url = buildPublicUrl(secretToken);
    return [
      url,
      'Name: $patientName',
      'Blood: $bloodType',
      'Conditions: $conditions',
      'Allergy: $allergy',
      'Medications: $medications',
      'Contact: $emergencyContact ($emergencyPhone)',
    ].join('\n');
  }
}
