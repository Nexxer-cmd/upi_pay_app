import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/domain/entities/transaction_entity.dart';
import 'package:upi_pay_app/domain/repositories/transaction_repository.dart';

/// Use case: Get transaction history with filters and pagination.
class GetTransactions {
  final TransactionRepository repository;

  const GetTransactions(this.repository);

  Future<Either<Failure, List<TransactionEntity>>> call({
    int page = 1,
    int pageSize = 20,
    TransactionStatus? statusFilter,
    TransactionType? typeFilter,
    String? searchQuery,
  }) {
    return repository.getTransactions(
      page: page,
      pageSize: pageSize,
      statusFilter: statusFilter,
      typeFilter: typeFilter,
      searchQuery: searchQuery,
    );
  }
}
