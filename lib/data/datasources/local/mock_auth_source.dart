import 'package:upi_pay_app/core/constants/app_constants.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';
import 'package:upi_pay_app/data/models/user_model.dart';

/// Mock authentication data source — simulates Firebase Auth.
/// Uses fixed OTP 123456 for deterministic testing.
class MockAuthSource {
  UserModel? _currentUser;
  bool _isLoggedIn = false;

  /// Simulate sending OTP — always succeeds after delay.
  Future<String> sendOtp(String phone) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return 'mock-verification-id-${phone.hashCode}';
  }

  /// Verify OTP — only accepts 123456.
  Future<UserModel> verifyOtp(String phone, String otp) async {
    await Future.delayed(const Duration(milliseconds: 1000));

    if (otp != AppStrings.mockOtp) {
      throw Exception('Wrong OTP');
    }

    _currentUser = UserModel(
      uid: 'user_${phone.hashCode.abs()}',
      name: AppConstants.mockUserName,
      phone: phone,
      vpa: AppConstants.mockUserVpa,
      kycStatus: 'verified',
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
    );
    _isLoggedIn = true;

    return _currentUser!;
  }

  /// Logout
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = null;
    _isLoggedIn = false;
  }

  /// Check login status
  bool get isLoggedIn => _isLoggedIn;

  /// Get current user
  UserModel? get currentUser => _currentUser;
}
