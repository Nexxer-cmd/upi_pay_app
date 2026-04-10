import 'package:upi_pay_app/domain/entities/user_entity.dart';

/// Data model for User — extends entity with JSON serialization.
class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.name,
    required super.phone,
    required super.vpa,
    super.kycStatus,
    required super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      vpa: json['vpa'] as String? ?? '',
      kycStatus: json['kyc_status'] as String? ?? 'verified',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'vpa': vpa,
      'kyc_status': kycStatus,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      uid: entity.uid,
      name: entity.name,
      phone: entity.phone,
      vpa: entity.vpa,
      kycStatus: entity.kycStatus,
      createdAt: entity.createdAt,
    );
  }
}
