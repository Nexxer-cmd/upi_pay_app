import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upi_pay_app/data/datasources/local/mock_wallet_source.dart';
import 'package:upi_pay_app/data/repositories/wallet_repository_impl.dart';
import 'package:upi_pay_app/domain/entities/wallet_entity.dart';
import 'package:upi_pay_app/domain/repositories/wallet_repository.dart';

// ─── Data Source ───────────────────────────────────────────
final mockWalletSourceProvider = Provider<MockWalletSource>((ref) {
  return MockWalletSource();
});

// ─── Repository ───────────────────────────────────────────
final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return WalletRepositoryImpl(ref.read(mockWalletSourceProvider));
});

// ─── Wallet State ─────────────────────────────────────────

class WalletState {
  final WalletEntity? wallet;
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const WalletState({
    this.wallet,
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  WalletState copyWith({
    WalletEntity? wallet,
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return WalletState(
      wallet: wallet ?? this.wallet,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

class WalletNotifier extends StateNotifier<WalletState> {
  final WalletRepository _repository;

  WalletNotifier(this._repository) : super(const WalletState()) {
    loadWallet();
  }

  Future<void> loadWallet() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.getWallet();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (wallet) => state = state.copyWith(isLoading: false, wallet: wallet),
    );
  }

  Future<void> addMoney(double amount) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    final result = await _repository.addMoney(amount);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (wallet) => state = state.copyWith(
        isLoading: false,
        wallet: wallet,
        successMessage: '₹${amount.toStringAsFixed(0)} added to wallet',
      ),
    );
  }

  Future<void> withdraw(double amount) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    final result = await _repository.withdraw(amount);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (wallet) => state = state.copyWith(
        isLoading: false,
        wallet: wallet,
        successMessage: '₹${amount.toStringAsFixed(0)} withdrawn to bank',
      ),
    );
  }
}

final walletProvider =
    StateNotifierProvider<WalletNotifier, WalletState>((ref) {
  return WalletNotifier(ref.read(walletRepositoryProvider));
});
