import 'package:upi_pay_app/domain/entities/contact_entity.dart';

/// Data model for Contact — extends entity with JSON serialization.
class ContactModel extends ContactEntity {
  const ContactModel({
    required super.name,
    required super.phone,
    super.vpa,
    super.isFavorite,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      vpa: json['vpa'] as String?,
      isFavorite: json['is_favorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'vpa': vpa,
      'is_favorite': isFavorite,
    };
  }
}
