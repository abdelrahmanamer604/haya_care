class DoctorProfileModel {
  final String name;
  final String specialty;
  final String clinic;
  final String experience;
  final String licenseNumber;
  final String bio;
  final String avatarPath;
  final String initials;
  final bool isVerified;
  final bool isAvailable;
  final bool alertsEnabled;
  final List<Map<String, String>> workSlots;

  const DoctorProfileModel({
    required this.name,
    required this.specialty,
    required this.clinic,
    required this.experience,
    required this.licenseNumber,
    required this.bio,
    this.avatarPath = '',
    this.initials = 'DR',
    this.isVerified = false,
    this.isAvailable = true,
    this.alertsEnabled = true,
    this.workSlots = const [],
  });

  DoctorProfileModel copyWith({
    String? name,
    String? specialty,
    String? clinic,
    String? experience,
    String? licenseNumber,
    String? bio,
    String? avatarPath,
    String? initials,
    bool? isVerified,
    bool? isAvailable,
    bool? alertsEnabled,
    List<Map<String, String>>? workSlots,
  }) =>
      DoctorProfileModel(
        name: name ?? this.name,
        specialty: specialty ?? this.specialty,
        clinic: clinic ?? this.clinic,
        experience: experience ?? this.experience,
        licenseNumber: licenseNumber ?? this.licenseNumber,
        bio: bio ?? this.bio,
        avatarPath: avatarPath ?? this.avatarPath,
        initials: initials ?? this.initials,
        isVerified: isVerified ?? this.isVerified,
        isAvailable: isAvailable ?? this.isAvailable,
        alertsEnabled: alertsEnabled ?? this.alertsEnabled,
        workSlots: workSlots ?? this.workSlots,
      );
}
