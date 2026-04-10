import 'package:upi_pay_app/core/constants/app_constants.dart';
import 'package:upi_pay_app/data/models/wallet_model.dart';

/// Mock wallet data source — simulates wallet operations.
class MockWalletSource {
  WalletModel _wallet = WalletModel(
    balance: AppConstants.mockWalletBalance,
    lastUpdated: DateTime.now(),
  );

  /// Get current wallet.
  Future<WalletModel> getWallet() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _wallet;
  }

  /// Add money to wallet.
  Future<WalletModel> addMoney(double amount) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _wallet = _wallet.copyWith(
      balance: _wallet.balance + amount,
      lastUpdated: DateTime.now(),
    );
    return _wallet;
  }

  /// Withdraw money from wallet.
  Future<WalletModel> withdraw(double amount) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (_wallet.balance < amount) {
      throw Exception('Insufficient wallet balance');
    }
    _wallet = _wallet.copyWith(
      balance: _wallet.balance - amount,
      lastUpdated: DateTime.now(),
    );
    return _wallet;
  }
}
