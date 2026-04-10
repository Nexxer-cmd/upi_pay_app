import 'package:dartz/dartz.dart';
import 'package:upi_pay_app/core/errors/failures.dart';

/// Abstract payment repository — handles UPI payment operations.
abstract class PaymentRepository {
  /// Validate a UPI VPA and return the account holder name.
  Future<Either<Failure, String>> validateVpa(String vpa);

  /// Send money via UPI.
  /// Returns a map with: transactionId, upiRefNo, status, errorCode/message.
  Future<Either<Failure, Map<String, dynamic>>> sendMoney({
    required double amount,
    required String senderVpa,
    required String receiverVpa,
    required String receiverName,
    required String pin,
    String? note,
    required String idempotencyKey,
  });

  /// Check the status of a pending payment.
  Future<Either<Failure, String>> checkPaymentStatus(String transactionId);
}
