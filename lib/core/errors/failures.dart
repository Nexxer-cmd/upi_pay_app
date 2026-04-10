import 'package:equatable/equatable.dart';

/// Base failure class for Clean Architecture error handling.
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

// ─── Concrete Failures ─────────────────────────────────────

/// Server-side errors (API, Firebase)
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

/// Network connectivity issues
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection. Please check your network.',
  });
}

/// Local cache/storage errors
class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Failed to load local data.',
  });
}

/// Authentication errors
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});

  factory AuthFailure.invalidPhone() => const AuthFailure(
    message: 'Please enter a valid 10-digit mobile number.',
    code: 'INVALID_PHONE',
  );

  factory AuthFailure.wrongOtp() => const AuthFailure(
    message: 'Wrong OTP. Please try again.',
    code: 'WRONG_OTP',
  );

  factory AuthFailure.otpExpired() => const AuthFailure(
    message: 'OTP has expired. Please request a new one.',
    code: 'OTP_EXPIRED',
  );

  factory AuthFailure.sessionExpired() => const AuthFailure(
    message: 'Session expired. Please login again.',
    code: 'SESSION_EXPIRED',
  );
}

/// UPI-specific payment failures
class PaymentFailure extends Failure {
  const PaymentFailure({required super.message, super.code});

  factory PaymentFailure.fromUpiCode(String upiCode) {
    const errorMap = {
      'U16': 'This UPI ID is not registered.',
      'U30': 'Transaction limit exceeded.',
      'U43': 'Transaction declined by bank.',
      'U69': 'Bank is currently unavailable.',
      'U90': 'Transaction timed out.',
      'ZM': 'Insufficient funds.',
      'ZO': 'Transaction not permitted by bank.',
    };

    return PaymentFailure(
      message: errorMap[upiCode] ?? 'Payment failed. Try again.',
      code: upiCode,
    );
  }

  factory PaymentFailure.dailyLimitExceeded() => const PaymentFailure(
    message: 'Daily transaction limit of ₹1,00,000 reached.',
    code: 'DAILY_LIMIT',
  );

  factory PaymentFailure.maxTransactions() => const PaymentFailure(
    message: 'Maximum 20 transactions per day reached.',
    code: 'MAX_TXN',
  );

  factory PaymentFailure.invalidAmount() => const PaymentFailure(
    message: 'Amount must be between ₹1 and ₹1,00,000.',
    code: 'INVALID_AMOUNT',
  );

  factory PaymentFailure.invalidVpa() => const PaymentFailure(
    message: 'Invalid UPI ID. Please check and try again.',
    code: 'INVALID_VPA',
  );

  factory PaymentFailure.pinLocked() => const PaymentFailure(
    message: 'UPI PIN locked for 24 hours due to wrong attempts.',
    code: 'PIN_LOCKED',
  );

  factory PaymentFailure.wrongPin(int remaining) => PaymentFailure(
    message: 'Wrong PIN. $remaining attempt(s) remaining.',
    code: 'WRONG_PIN',
  );

  factory PaymentFailure.duplicatePayment() => const PaymentFailure(
    message: 'Duplicate transaction detected. Previous payment is being processed.',
    code: 'DUPLICATE',
  );
}

/// Validation failures
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}
