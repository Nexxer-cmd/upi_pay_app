import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/domain/entities/transaction_entity.dart';

/// Abstract transaction repository — handles transaction history.
abstract class TransactionRepository {
  /// Get transactions with optional filtering and pagination.
  Future<Either<Failure, List<TransactionEntity>>> getTransactions({
    int page = 1,
    int pageSize = 20,
    TransactionStatus? statusFilter,
    TransactionType? typeFilter,
    String? searchQuery,
  });

  /// Get a single transaction by ID.
  Future<Either<Failure, TransactionEntity>> getTransactionById(String id);

  /// Add a new transaction to the history (after a payment).
  Future<Either<Failure, void>> addTransaction(TransactionEntity transaction);
}
