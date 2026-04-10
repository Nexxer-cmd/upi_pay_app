import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/data/datasources/local/mock_payment_source.dart';
import 'package:upi_pay_app/domain/repositories/payment_repository.dart';

/// Payment repository implementation backed by mock data source.
class PaymentRepositoryImpl implements PaymentRepository {
  final MockPaymentSource _dataSource;

  PaymentRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, String>> validateVpa(String vpa) async {
    try {
      final name = await _dataSource.validateVpa(vpa);
      return Right(name);
    } catch (e) {
      return Left(PaymentFailure.invalidVpa());
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> sendMoney({
    required double amount,
    required String senderVpa,
    required String receiverVpa,
    required String receiverName,
    required String pin,
    String? note,
    required String idempotencyKey,
  }) async {
    try {
      final result = await _dataSource.sendMoney(
        amount: amount,
        senderVpa: senderVpa,
        receiverVpa: receiverVpa,
        receiverName: receiverName,
        pin: pin,
        note: note,
        idempotencyKey: idempotencyKey,
      );
      return Right(result);
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('WRONG_PIN')) {
        return Left(PaymentFailure.wrongPin(2));
      }
      if (msg.contains('DUPLICATE')) {
        return Left(PaymentFailure.duplicatePayment());
      }
      if (msg.contains('INVALID_AMOUNT')) {
        return Left(PaymentFailure.invalidAmount());
      }
      return Left(PaymentFailure(message: msg));
    }
  }

  @override
  Future<Either<Failure, String>> checkPaymentStatus(String transactionId) async {
    try {
      final status = await _dataSource.checkPaymentStatus(transactionId);
      return Right(status);
    } catch (e) {
      return Left(PaymentFailure(message: e.toString()));
    }
  }
}
