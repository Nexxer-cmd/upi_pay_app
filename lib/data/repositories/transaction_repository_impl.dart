import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/data/datasources/local/mock_transaction_source.dart';
import 'package:upi_pay_app/data/models/transaction_model.dart';
import 'package:upi_pay_app/domain/entities/transaction_entity.dart';
import 'package:upi_pay_app/domain/repositories/transaction_repository.dart';

/// Transaction repository implementation backed by mock data source.
class TransactionRepositoryImpl implements TransactionRepository {
  final MockTransactionSource _dataSource;

  TransactionRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactions({
    int page = 1,
    int pageSize = 20,
    TransactionStatus? statusFilter,
    TransactionType? typeFilter,
    String? searchQuery,
  }) async {
    try {
      final transactions = await _dataSource.getTransactions(
        page: page,
        pageSize: pageSize,
        statusFilter: statusFilter,
        typeFilter: typeFilter,
        searchQuery: searchQuery,
      );
      return Right(transactions);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, TransactionEntity>> getTransactionById(String id) async {
    try {
      final transaction = await _dataSource.getTransactionById(id);
      if (transaction == null) {
        return const Left(CacheFailure(message: 'Transaction not found'));
      }
      return Right(transaction);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addTransaction(TransactionEntity transaction) async {
    try {
      await _dataSource.addTransaction(
        TransactionModel.fromEntity(transaction),
      );
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }
}
