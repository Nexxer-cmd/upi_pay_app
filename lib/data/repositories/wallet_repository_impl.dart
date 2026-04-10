import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/data/datasources/local/mock_wallet_source.dart';
import 'package:upi_pay_app/domain/entities/wallet_entity.dart';
import 'package:upi_pay_app/domain/repositories/wallet_repository.dart';

/// Wallet repository implementation backed by mock data source.
class WalletRepositoryImpl implements WalletRepository {
  final MockWalletSource _dataSource;

  WalletRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, WalletEntity>> getWallet() async {
    try {
      final wallet = await _dataSource.getWallet();
      return Right(wallet);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, WalletEntity>> addMoney(double amount) async {
    try {
      final wallet = await _dataSource.addMoney(amount);
      return Right(wallet);
    } catch (e) {
      return Left(PaymentFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, WalletEntity>> withdraw(double amount) async {
    try {
      final wallet = await _dataSource.withdraw(amount);
      return Right(wallet);
    } catch (e) {
      if (e.toString().contains('Insufficient')) {
        return Left(const PaymentFailure(
          message: 'Insufficient wallet balance',
          code: 'INSUFFICIENT_WALLET',
        ));
      }
      return Left(PaymentFailure(message: e.toString()));
    }
  }
}
