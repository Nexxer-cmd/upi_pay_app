import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/data/datasources/local/mock_auth_source.dart';
import 'package:upi_pay_app/domain/entities/user_entity.dart';
import 'package:upi_pay_app/domain/repositories/auth_repository.dart';

/// Auth repository implementation backed by mock data source.
class AuthRepositoryImpl implements AuthRepository {
  final MockAuthSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, String>> sendOtp(String phone) async {
    try {
      final verificationId = await _dataSource.sendOtp(phone);
      return Right(verificationId);
    } catch (e) {
      return Left(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> verifyOtp(String phone, String otp) async {
    try {
      final user = await _dataSource.verifyOtp(phone, otp);
      return Right(user);
    } catch (e) {
      if (e.toString().contains('Wrong OTP')) {
        return Left(AuthFailure.wrongOtp());
      }
      return Left(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _dataSource.logout();
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return _dataSource.isLoggedIn;
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    return _dataSource.currentUser;
  }
}
