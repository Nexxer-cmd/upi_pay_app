import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/domain/repositories/auth_repository.dart';

/// Use case: Send OTP to a phone number.
class SendOtp {
  final AuthRepository repository;

  const SendOtp(this.repository);

  Future<Either<Failure, String>> call(String phone) {
    return repository.sendOtp(phone);
  }
}
