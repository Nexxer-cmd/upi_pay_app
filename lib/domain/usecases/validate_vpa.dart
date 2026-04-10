import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/domain/repositories/payment_repository.dart';

/// Use case: Validate a UPI VPA (Virtual Payment Address).
class ValidateVpa {
  final PaymentRepository repository;

  const ValidateVpa(this.repository);

  /// Returns the account holder name for a valid VPA.
  Future<Either<Failure, String>> call(String vpa) {
    return repository.validateVpa(vpa);
  }
}
