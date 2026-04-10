import 'package:equatable/equatable.dart';

/// Domain entity representing the user's wallet.
class WalletEntity extends Equatable {
  final double balance;
  final DateTime lastUpdated;

  const WalletEntity({
    required this.balance,
    required this.lastUpdated,
  });

  /// Whether the wallet has sufficient balance for an amount
  bool hasSufficientBalance(double amount) => balance >= amount;

  @override
  List<Object?> get props => [balance, lastUpdated];
}
