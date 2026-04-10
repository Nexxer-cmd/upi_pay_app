/// Sealed class representing all possible states for payment operations.
/// Every network call must handle all 5 states.
sealed class PaymentState {
  const PaymentState();
}

class PaymentIdle extends PaymentState {
  const PaymentIdle();
}

class PaymentLoading extends PaymentState {
  const PaymentLoading();
}

class PaymentSuccess extends PaymentState {
  final String transactionId;
  final String upiRefNo;
  final double amount;
  final String receiverName;
  final String receiverVpa;
  final DateTime timestamp;

  const PaymentSuccess({
    required this.transactionId,
    required this.upiRefNo,
    required this.amount,
    required this.receiverName,
    required this.receiverVpa,
    required this.timestamp,
  });
}

class PaymentFailed extends PaymentState {
  final String errorCode;
  final String errorMessage;
  final String? transactionId;

  const PaymentFailed({
    required this.errorCode,
    required this.errorMessage,
    this.transactionId,
  });
}

class PaymentPending extends PaymentState {
  final String transactionId;
  final String upiRefNo;
  final double amount;

  const PaymentPending({
    required this.transactionId,
    required this.upiRefNo,
    required this.amount,
  });
}

/// Generic async state for any data fetching operation.
sealed class AsyncState<T> {
  const AsyncState();
}

class AsyncIdle<T> extends AsyncState<T> {
  const AsyncIdle();
}

class AsyncLoading<T> extends AsyncState<T> {
  const AsyncLoading();
}

class AsyncData<T> extends AsyncState<T> {
  final T data;
  const AsyncData(this.data);
}

class AsyncError<T> extends AsyncState<T> {
  final String message;
  final String? code;
  const AsyncError(this.message, {this.code});
}
