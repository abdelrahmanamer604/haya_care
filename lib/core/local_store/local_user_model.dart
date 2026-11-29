class LocalUser {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String password;
  final String role; // 'patient' | 'doctor' | 'admin'
  final String specialty;
  final String hospital;
  final String experience;
  final String licenseNumber;
  final String bio;
  final String avatarPath;
  final String licenseFilePath;
  final String qualificationFilePath;
  final String cvFilePath;
  final List<Map<String, String>> availabilitySlots;
  final String lastSeenIso;
  final bool isAvailable;
  final bool isApproved;
  final bool isAdmin;
  final bool isSuperAdmin;

  const LocalUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.password = '',
    required this.role,
    this.specialty = '',
    this.hospital = '',
    this.experience = '',
    this.licenseNumber = '',
    this.bio = '',
    this.avatarPath = '',
    this.licenseFilePath = '',
    this.qualificationFilePath = '',
    this.cvFilePath = '',
    this.availabilitySlots = const [],
    this.lastSeenIso = '',
    this.isAvailable = false,
    this.isApproved = false,
    this.isAdmin = false,
    this.isSuperAdmin = false,
  });

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (parts.isNotEmpty && parts[0].length >= 2) {
      return parts[0].substring(0, 2).toUpperCase();
    }
    return parts.isNotEmpty ? parts[0].toUpperCase() : 'HC';
  }

  LocalUser copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? password,
    String? role,
    String? specialty,
    String? hospital,
    String? experience,
    String? licenseNumber,
    String? bio,
    String? avatarPath,
    String? licenseFilePath,
    String? qualificationFilePath,
    String? cvFilePath,
    List<Map<String, String>>? availabilitySlots,
    String? lastSeenIso,
    bool? isAvailable,
    bool? isApproved,
    bool? isAdmin,
    bool? isSuperAdmin,
  }) {
    return LocalUser(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      role: role ?? this.role,
      specialty: specialty ?? this.specialty,
      hospital: hospital ?? this.hospital,
      experience: experience ?? this.experience,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      bio: bio ?? this.bio,
      avatarPath: avatarPath ?? this.avatarPath,
      licenseFilePath: licenseFilePath ?? this.licenseFilePath,
      qualificationFilePath: qualificationFilePath ?? this.qualificationFilePath,
      cvFilePath: cvFilePath ?? this.cvFilePath,
      availabilitySlots: availabilitySlots ?? this.availabilitySlots,
      lastSeenIso: lastSeenIso ?? this.lastSeenIso,
      isAvailable: isAvailable ?? this.isAvailable,
      isApproved: isApproved ?? this.isApproved,
      isAdmin: isAdmin ?? this.isAdmin,
      isSuperAdmin: isSuperAdmin ?? this.isSuperAdmin,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'password': password,
        'role': role,
        'specialty': specialty,
        'hospital': hospital,
        'experience': experience,
        'licenseNumber': licenseNumber,
        'bio': bio,
        'avatarPath': avatarPath,
        'licenseFilePath': licenseFilePath,
        'qualificationFilePath': qualificationFilePath,
        'cvFilePath': cvFilePath,
        'availabilitySlots': availabilitySlots,
        'lastSeenIso': lastSeenIso,
        'isAvailable': isAvailable,
        'isApproved': isApproved,
        'isAdmin': isAdmin,
        'isSuperAdmin': isSuperAdmin,
      };

  factory LocalUser.fromJson(Map<String, dynamic> json) => LocalUser(
        id: json['id'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        password: json['password'] as String? ?? '',
        role: json['role'] as String? ?? 'patient',
        specialty: json['specialty'] as String? ?? '',
        hospital: json['hospital'] as String? ?? '',
        experience: json['experience'] as String? ?? '',
        licenseNumber: json['licenseNumber'] as String? ?? '',
        bio: json['bio'] as String? ?? '',
        avatarPath: json['avatarPath'] as String? ?? '',
        licenseFilePath: json['licenseFilePath'] as String? ?? '',
        qualificationFilePath: json['qualificationFilePath'] as String? ?? '',
        cvFilePath: json['cvFilePath'] as String? ?? '',
        availabilitySlots: (json['availabilitySlots'] as List<dynamic>?)
                ?.whereType<Map>()
                .map((e) => {
                      'day': '${e['day'] ?? ''}',
                      'time': '${e['time'] ?? ''}',
                    })
                .toList() ??
            const [],
        lastSeenIso: json['lastSeenIso'] as String? ?? '',
        isAvailable: json['isAvailable'] as bool? ?? false,
        isApproved: json['isApproved'] as bool? ?? false,
        isAdmin: json['isAdmin'] as bool? ?? false,
        isSuperAdmin: json['isSuperAdmin'] as bool? ?? false,
      );
}
