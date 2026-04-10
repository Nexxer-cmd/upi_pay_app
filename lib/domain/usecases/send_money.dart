import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';
import 'package:upi_pay_app/domain/repositories/payment_repository.dart';

/// Use case: Send money via UPI.
class SendMoney {
  final PaymentRepository repository;

  const SendMoney(this.repository);

  Future<Either<Failure, Map<String, dynamic>>> call({
    required double amount,
    required String senderVpa,
    required String receiverVpa,
    required String receiverName,
    required String pin,
    String? note,
    required String idempotencyKey,
  }) {
    return repository.sendMoney(
      amount: amount,
      senderVpa: senderVpa,
      receiverVpa: receiverVpa,
      receiverName: receiverName,
      pin: pin,
      note: note,
      idempotencyKey: idempotencyKey,
    );
  }
}
