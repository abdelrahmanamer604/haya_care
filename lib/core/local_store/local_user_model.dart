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
  final bool isAvailable;
  final bool isApproved;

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
    this.isAvailable = false,
    this.isApproved = false,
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
    bool? isAvailable,
    bool? isApproved,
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
      isAvailable: isAvailable ?? this.isAvailable,
      isApproved: isApproved ?? this.isApproved,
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
        'isAvailable': isAvailable,
        'isApproved': isApproved,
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
        isAvailable: json['isAvailable'] as bool? ?? false,
        isApproved: json['isApproved'] as bool? ?? false,
      );
}
