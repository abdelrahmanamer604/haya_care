class EmergencyQrPayloadBuilder {
  EmergencyQrPayloadBuilder._();

  static const String baseEmergencyUrl = 'https://hayacare.app/e';

  /// Reserved for backend integration when `/e/<token>` public page is hosted.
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
    return [
      'HayaCare Emergency Card',
      'ID: $secretToken',
      'Name: $patientName',
      'Blood Type: $bloodType',
      'Conditions: $conditions',
      'Allergy: $allergy',
      'Medications: $medications',
      'Emergency Contact: $emergencyContact ($emergencyPhone)',
    ].join('\n');
  }
}
