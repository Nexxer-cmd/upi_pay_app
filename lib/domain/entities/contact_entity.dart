import 'package:equatable/equatable.dart';

/// Domain entity representing a UPI-enabled contact.
class ContactEntity extends Equatable {
  final String name;
  final String phone;
  final String? vpa;
  final bool isFavorite;

  const ContactEntity({
    required this.name,
    required this.phone,
    this.vpa,
    this.isFavorite = false,
  });

  /// Avatar initial from name
  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  /// Whether this contact has a linked UPI ID
  bool get hasUpi => vpa != null && vpa!.isNotEmpty;

  @override
  List<Object?> get props => [name, phone, vpa, isFavorite];
}
