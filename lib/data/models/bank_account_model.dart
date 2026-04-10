import 'package:upi_pay_app/domain/entities/bank_account_entity.dart';

/// Data model for BankAccount — extends entity with JSON serialization.
class BankAccountModel extends BankAccountEntity {
  const BankAccountModel({
    required super.id,
    required super.bankName,
    required super.maskedAccountNumber,
    required super.ifsc,
    super.isPrimary,
    required super.handle,
    super.balance,
  });

  factory BankAccountModel.fromJson(Map<String, dynamic> json) {
    return BankAccountModel(
      id: json['id'] as String? ?? '',
      bankName: json['bank_name'] as String? ?? '',
      maskedAccountNumber: json['masked_account'] as String? ?? '',
      ifsc: json['ifsc'] as String? ?? '',
      isPrimary: json['is_primary'] as bool? ?? false,
      handle: json['handle'] as String? ?? '',
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bank_name': bankName,
      'masked_account': maskedAccountNumber,
      'ifsc': ifsc,
      'is_primary': isPrimary,
      'handle': handle,
      'balance': balance,
    };
  }
}
