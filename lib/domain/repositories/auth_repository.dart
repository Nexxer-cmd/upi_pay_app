import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/domain/entities/user_entity.dart';

/// Abstract auth repository — Clean Architecture contract.
abstract class AuthRepository {
  /// Send OTP to the given phone number.
  /// Returns the verification ID on success.
  Future<Either<Failure, String>> sendOtp(String phone);

  /// Verify the OTP code.
  /// Returns the authenticated user on success.
  Future<Either<Failure, UserEntity>> verifyOtp(String phone, String otp);

  /// Log out the current user.
  Future<Either<Failure, void>> logout();

  /// Check if a user is currently logged in.
  Future<bool> isLoggedIn();

  /// Get the currently logged-in user, if any.
  Future<UserEntity?> getCurrentUser();
}
