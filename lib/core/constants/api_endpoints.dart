/// API endpoints for the UPI Pay backend.
/// In mock mode, these are intercepted by the local data source.
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.upipay.in/v1';

  // ─── Auth ──────────────────────────────────────────────────
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String refreshToken = '/auth/refresh';

  // ─── UPI ───────────────────────────────────────────────────
  static const String validateVpa = '/upi/validate';
  static const String initiatePayment = '/upi/pay';
  static const String checkStatus = '/upi/status';

  // ─── Transactions ──────────────────────────────────────────
  static const String transactions = '/transactions';
  static String transactionDetail(String id) => '/transactions/$id';

  // ─── Wallet ────────────────────────────────────────────────
  static const String walletBalance = '/wallet/balance';
  static const String walletAddMoney = '/wallet/add';
  static const String walletWithdraw = '/wallet/withdraw';

  // ─── User ──────────────────────────────────────────────────
  static const String userProfile = '/user/profile';
  static const String linkedAccounts = '/user/accounts';
  static const String upiIds = '/user/upi-ids';

  // ─── Contacts ──────────────────────────────────────────────
  static const String contacts = '/contacts/upi';
}
