import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upi_pay_app/data/datasources/local/mock_payment_source.dart';
import 'package:upi_pay_app/data/repositories/payment_repository_impl.dart';
import 'package:upi_pay_app/domain/repositories/payment_repository.dart';

// ─── Data Source ───────────────────────────────────────────
final mockPaymentSourceProvider = Provider<MockPaymentSource>((ref) {
  return MockPaymentSource();
});

// ─── Repository ───────────────────────────────────────────
final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepositoryImpl(ref.read(mockPaymentSourceProvider));
});

// ─── Payment State ────────────────────────────────────────

class PaymentFlowState {
  final bool isValidating;
  final String? recipientName;
  final String? validationError;
  final bool isProcessing;
  final Map<String, dynamic>? result;
  final String? paymentError;

  const PaymentFlowState({
    this.isValidating = false,
    this.recipientName,
    this.validationError,
    this.isProcessing = false,
    this.result,
    this.paymentError,
  });

  PaymentFlowState copyWith({
    bool? isValidating,
    String? recipientName,
    String? validationError,
    bool? isProcessing,
    Map<String, dynamic>? result,
    String? paymentError,
  }) {
    return PaymentFlowState(
      isValidating: isValidating ?? this.isValidating,
      recipientName: recipientName ?? this.recipientName,
      validationError: validationError,
      isProcessing: isProcessing ?? this.isProcessing,
      result: result ?? this.result,
      paymentError: paymentError,
    );
  }
}

class PaymentNotifier extends StateNotifier<PaymentFlowState> {
  final PaymentRepository _repository;

  PaymentNotifier(this._repository) : super(const PaymentFlowState());

  Future<void> validateVpa(String vpa) async {
    state = state.copyWith(isValidating: true, validationError: null);
    final result = await _repository.validateVpa(vpa);
    result.fold(
      (failure) => state = state.copyWith(
        isValidating: false,
        validationError: failure.message,
      ),
      (name) => state = state.copyWith(
        isValidating: false,
        recipientName: name,
      ),
    );
  }

  Future<Map<String, dynamic>?> sendMoney({
    required double amount,
    required String senderVpa,
    required String receiverVpa,
    required String receiverName,
    required String pin,
    String? note,
    required String idempotencyKey,
  }) async {
    state = state.copyWith(isProcessing: true, paymentError: null);
    final result = await _repository.sendMoney(
      amount: amount,
      senderVpa: senderVpa,
      receiverVpa: receiverVpa,
      receiverName: receiverName,
      pin: pin,
      note: note,
      idempotencyKey: idempotencyKey,
    );
    return result.fold(
      (failure) {
        state = state.copyWith(
          isProcessing: false,
          paymentError: failure.message,
        );
        return null;
      },
      (data) {
        state = state.copyWith(isProcessing: false, result: data);
        return data;
      },
    );
  }

  void reset() {
    state = const PaymentFlowState();
  }
}

final paymentProvider =
    StateNotifierProvider<PaymentNotifier, PaymentFlowState>((ref) {
  return PaymentNotifier(ref.read(paymentRepositoryProvider));
});
