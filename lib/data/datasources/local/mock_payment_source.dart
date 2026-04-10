import 'dart:math';
import 'package:upi_pay_app/core/constants/app_constants.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';

/// Mock payment data source — simulates UPI payment processing.
/// Payment outcomes: 70% success, 15% pending, 15% failed.
class MockPaymentSource {
  final _random = Random();
  final Set<String> _processedKeys = {};

  static const String _correctPin = '123456';

  /// Validate a VPA — returns account holder name.
  Future<String> validateVpa(String vpa) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Fail for obviously invalid VPAs
    final parts = vpa.split('@');
    if (parts.length != 2 || parts[0].length < 3) {
      throw Exception('Invalid UPI ID');
    }

    // Return a mock name based on VPA
    final username = parts[0];
    return '${username[0].toUpperCase()}${username.substring(1)} User';
  }

  /// Process a UPI payment — simulates realistic delays and outcomes.
  Future<Map<String, dynamic>> sendMoney({
    required double amount,
    required String senderVpa,
    required String receiverVpa,
    required String receiverName,
    required String pin,
    String? note,
    required String idempotencyKey,
  }) async {
    // Check for duplicate payment
    if (_processedKeys.contains(idempotencyKey)) {
      throw Exception('DUPLICATE');
    }
    _processedKeys.add(idempotencyKey);

    // Verify PIN
    if (pin != _correctPin) {
      throw Exception('WRONG_PIN');
    }

    // Check amount limits
    if (amount < AppConstants.minTxnAmount || amount > AppConstants.maxTxnAmount) {
      throw Exception('INVALID_AMOUNT');
    }

    // Simulate processing delay (1-2 seconds)
    await Future.delayed(Duration(
      milliseconds: 1000 + _random.nextInt(1000),
    ));

    // Determine outcome: 70% success, 15% pending, 15% failed
    final roll = _random.nextDouble();
    final txnId = 'TXN${DateTime.now().millisecondsSinceEpoch}${_random.nextInt(9999)}';
    final upiRefNo = '${_random.nextInt(900000000) + 100000000}';

    if (roll < 0.70) {
      return {
        'status': 'success',
        'transaction_id': txnId,
        'upi_ref_no': upiRefNo,
      };
    } else if (roll < 0.85) {
      return {
        'status': 'pending',
        'transaction_id': txnId,
        'upi_ref_no': upiRefNo,
      };
    } else {
      final codes = ['U43', 'U69', 'U90', 'ZM'];
      final errorCode = codes[_random.nextInt(codes.length)];
      return {
        'status': 'failed',
        'transaction_id': txnId,
        'upi_ref_no': upiRefNo,
        'error_code': errorCode,
        'error_message': AppStrings.upiErrors[errorCode] ?? 'Payment failed',
      };
    }
  }

  /// Check status of a pending transaction.
  Future<String> checkPaymentStatus(String transactionId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // 80% resolve to success, 20% stay pending
    return _random.nextDouble() < 0.8 ? 'success' : 'pending';
  }
}
