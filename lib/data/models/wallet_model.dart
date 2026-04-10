import 'package:upi_pay_app/domain/entities/wallet_entity.dart';

/// Data model for Wallet — extends entity with JSON serialization.
class WalletModel extends WalletEntity {
  const WalletModel({
    required super.balance,
    required super.lastUpdated,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      lastUpdated: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'balance': balance,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  /// Create a copy with updated balance
  WalletModel copyWith({double? balance, DateTime? lastUpdated}) {
    return WalletModel(
      balance: balance ?? this.balance,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
