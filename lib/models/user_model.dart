class UserModel {
  final String id;
  final String name;
  final String email;
  final String? phone; // new
  final String role;
  final String? specialty; // kept for backward compatibility
  // Doctor-specific fields
  final String? professionalTitle;
  final String? professionalBio;
  final double? consultationFee;
  final String? languages;
  final String? registrationNumber;
  final String? licenseNumber;
  final double? locationLat;
  final double? locationLng;
  final String? avatarUrl;
  final bool isBlocked;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.specialty,
    this.professionalTitle,
    this.professionalBio,
    this.consultationFee,
    this.languages,
    this.registrationNumber,
    this.licenseNumber,
    this.locationLat,
    this.locationLng,
    this.avatarUrl,
    required this.isBlocked,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      role: json['role'] as String,
      specialty: json['specialty'] as String?,
      professionalTitle: json['professional_title'] as String?,
      professionalBio: json['professional_bio'] as String?,
      consultationFee: (json['consultation_fee'] as num?)?.toDouble(),
      languages: json['languages'] as String?,
      registrationNumber: json['registration_number'] as String?,
      licenseNumber: json['license_number'] as String?,
      locationLat: (json['location_lat'] as num?)?.toDouble(),
      locationLng: (json['location_lng'] as num?)?.toDouble(),
      avatarUrl: json['avatar_url'] as String?,
      isBlocked: json['is_blocked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'specialty': specialty,
      'professional_title': professionalTitle,
      'professional_bio': professionalBio,
      'consultation_fee': consultationFee,
      'languages': languages,
      'registration_number': registrationNumber,
      'license_number': licenseNumber,
      'location_lat': locationLat,
      'location_lng': locationLng,
      'avatar_url': avatarUrl,
      'is_blocked': isBlocked,
    };
  }
}