import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/domain/entities/wallet_entity.dart';

/// Abstract wallet repository — handles wallet balance and transactions.
abstract class WalletRepository {
  /// Get current wallet state (balance + last updated).
  Future<Either<Failure, WalletEntity>> getWallet();

  /// Add money to the wallet.
  Future<Either<Failure, WalletEntity>> addMoney(double amount);

  /// Withdraw money from the wallet to linked bank.
  Future<Either<Failure, WalletEntity>> withdraw(double amount);
}
