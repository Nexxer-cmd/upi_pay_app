import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/domain/entities/user_entity.dart';
import 'package:upi_pay_app/domain/repositories/auth_repository.dart';

/// Use case: Verify OTP and authenticate user.
class VerifyOtp {
  final AuthRepository repository;

  const VerifyOtp(this.repository);

  Future<Either<Failure, UserEntity>> call(String phone, String otp) {
    return repository.verifyOtp(phone, otp);
  }
}
