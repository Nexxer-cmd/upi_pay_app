import 'package:equatable/equatable.dart';

/// Domain entity representing a UPI Pay user.
class UserEntity extends Equatable {
  final String uid;
  final String name;
  final String phone;
  final String vpa;
  final String kycStatus; // 'verified' | 'pending' | 'rejected'
  final DateTime createdAt;

  const UserEntity({
    required this.uid,
    required this.name,
    required this.phone,
    required this.vpa,
    this.kycStatus = 'verified',
    required this.createdAt,
  });

  @override
  List<Object?> get props => [uid, name, phone, vpa, kycStatus, createdAt];

  /// Display initial for avatar
  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';
}
