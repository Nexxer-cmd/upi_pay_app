/// UPI & RBI-mandated constants and app-wide configuration.
class AppConstants {
  AppConstants._();

  // ─── UPI Transaction Limits (RBI Mandated) ─────────────────
  static const double maxTxnAmount = 100000; // ₹1,00,000 per transaction
  static const double maxDailyAmount = 100000; // ₹1,00,000 per day total
  static const int maxDailyTxns = 20; // Max 20 transactions per day
  static const double minTxnAmount = 1; // Minimum ₹1
  static const double dailyLimitWarningPercent = 0.80; // Warn at 80%

  // ─── UPI PIN ───────────────────────────────────────────────
  static const int upiPinLength = 6;
  static const int maxPinAttempts = 3;
  static const Duration pinLockDuration = Duration(hours: 24);

  // ─── OTP ───────────────────────────────────────────────────
  static const int otpLength = 6;
  static const int maxOtpResends = 3;
  static const List<int> otpResendDelays = [30, 60, 120]; // seconds

  // ─── Session ───────────────────────────────────────────────
  static const Duration sessionTimeout = Duration(minutes: 5);
  static const Duration splashDuration = Duration(milliseconds: 2200);

  // ─── Phone ─────────────────────────────────────────────────
  static const int phoneLength = 10;
  static const String countryCode = '+91';

  // ─── Pagination ────────────────────────────────────────────
  static const int pageSize = 20;

  // ─── Note ──────────────────────────────────────────────────
  static const int maxNoteLength = 50;

  // ─── Payment Processing ────────────────────────────────────
  static const Duration paymentProcessingDelay = Duration(milliseconds: 1500);
  static const Duration pendingAutoResolve = Duration(hours: 48);

  // ─── Supported UPI Handles ─────────────────────────────────
  static const List<String> supportedHandles = [
    '@okaxis',
    '@oksbi',
    '@okhdfcbank',
    '@okicici',
    '@ybl',
    '@paytm',
    '@upi',
    '@ibl',
    '@axl',
  ];

  // ─── Handle → Bank Mapping ─────────────────────────────────
  static const Map<String, String> handleToBank = {
    '@okaxis': 'Axis Bank',
    '@oksbi': 'State Bank of India',
    '@okhdfcbank': 'HDFC Bank',
    '@okicici': 'ICICI Bank',
    '@ybl': 'PhonePe (Yes Bank)',
    '@paytm': 'Paytm Payments Bank',
    '@upi': 'BHIM UPI',
    '@ibl': 'IDBI Bank',
    '@axl': 'Axis Bank',
  };

  // ─── Handle → Bank Logo Asset ──────────────────────────────
  static const Map<String, String> handleToIcon = {
    '@okaxis': 'assets/icons/bank_axis.png',
    '@oksbi': 'assets/icons/bank_sbi.png',
    '@okhdfcbank': 'assets/icons/bank_hdfc.png',
    '@okicici': 'assets/icons/bank_icici.png',
    '@ybl': 'assets/icons/bank_phonepe.png',
    '@paytm': 'assets/icons/bank_paytm.png',
    '@upi': 'assets/icons/bank_upi.png',
  };

  // ─── Mock User Data ────────────────────────────────────────
  static const String mockUserName = 'Arjun';
  static const String mockUserPhone = '9876543210';
  static const String mockUserVpa = 'arjun@okaxis';
  static const double mockBalance = 25750.0;
  static const double mockWalletBalance = 1500.0;
}
