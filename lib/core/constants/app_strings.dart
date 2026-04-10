/// All UI strings for UPI Pay App.
/// Centralized for easy localization (EN/HI).
class AppStrings {
  AppStrings._();

  // ─── App ───────────────────────────────────────────────────
  static const String appName = 'UPI Pay';
  static const String appTagline = 'Payments made magical ✨';

  // ─── Auth ──────────────────────────────────────────────────
  static const String loginTitle = 'Welcome back';
  static const String loginSubtitle = 'Enter your phone number to continue';
  static const String phoneHint = 'Enter 10-digit mobile number';
  static const String phonePrefix = '+91';
  static const String otpTitle = 'Verify OTP';
  static const String otpSubtitle = 'Enter the 6-digit code sent to';
  static const String otpResend = 'Resend OTP';
  static const String otpResendIn = 'Resend in';
  static const String invalidPhone = 'Please enter a valid 10-digit number';
  static const String invalidOtp = 'Please enter valid 6-digit OTP';
  static const String wrongOtp = 'Wrong OTP. Please try again.';
  static const String networkError = 'Network error. Check your connection.';
  static const String mockOtp = '123456'; // Fixed mock OTP for testing

  // ─── Home ──────────────────────────────────────────────────
  static const String greeting = 'Hey';
  static const String balanceTitle = 'Available Balance';
  static const String tapToReveal = 'Tap to reveal';
  static const String quickActions = 'Quick Actions';
  static const String recentTransactions = 'Recent Transactions';
  static const String viewAll = 'View All';
  static const String billPayments = 'Bill Payments';
  static const String offers = 'Offers & Rewards';

  // ─── Quick Actions ─────────────────────────────────────────
  static const String send = 'Send';
  static const String receive = 'Receive';
  static const String scan = 'Scan';
  static const String history = 'History';

  // ─── Send Money ────────────────────────────────────────────
  static const String sendMoney = 'Send Money';
  static const String byUpiId = 'UPI ID';
  static const String byPhone = 'Phone';
  static const String byContacts = 'Contacts';
  static const String enterUpiId = 'Enter UPI ID (e.g. name@okaxis)';
  static const String enterPhone = 'Enter phone number';
  static const String enterAmount = 'Enter Amount';
  static const String addNote = 'Add a note (optional)';
  static const String maxNoteLength = '50 characters max';
  static const String confirm = 'Confirm';
  static const String pay = 'Pay';
  static const String cancel = 'Cancel';
  static const String retry = 'Retry';

  // ─── UPI PIN ───────────────────────────────────────────────
  static const String enterUpiPin = 'Enter UPI PIN';
  static const String upiPinSubtitle = 'Enter your 6-digit UPI PIN to authorize';
  static const String wrongPin = 'Wrong PIN. You have %d attempts left.';
  static const String pinLocked = 'PIN locked for 24 hours due to too many wrong attempts.';

  // ─── Payment Status ────────────────────────────────────────
  static const String paymentSuccess = 'Payment Successful!';
  static const String paymentFailed = 'Payment Failed';
  static const String paymentPending = 'Payment Pending';
  static const String pendingMessage = 'Usually resolves within 48 hours';
  static const String backToHome = 'Back to Home';
  static const String shareReceipt = 'Share Receipt';

  // ─── QR ────────────────────────────────────────────────────
  static const String scanAndPay = 'Scan & Pay';
  static const String myQrCode = 'My QR Code';
  static const String scanQrSubtitle = 'Point camera at a UPI QR code';
  static const String shareQr = 'Share QR';
  static const String downloadQr = 'Save QR';
  static const String invalidQr = 'Invalid QR code. Try another.';
  static const String galleryPick = 'Pick from Gallery';
  static const String torch = 'Flash';

  // ─── Transaction History ───────────────────────────────────
  static const String transactions = 'Transactions';
  static const String today = 'Today';
  static const String yesterday = 'Yesterday';
  static const String noTransactions = 'No transactions yet';
  static const String filterBy = 'Filter by';
  static const String searchHint = 'Search by name, UPI ID, or amount';
  static const String all = 'All';
  static const String sent = 'Sent';
  static const String received = 'Received';
  static const String failed = 'Failed';

  // ─── Transaction Detail ────────────────────────────────────
  static const String transactionDetail = 'Transaction Details';
  static const String transactionId = 'Transaction ID';
  static const String upiRefNo = 'UPI Reference No.';
  static const String raiseDispute = 'Raise Dispute';
  static const String copiedToClipboard = 'Copied to clipboard';

  // ─── Wallet ─────────────────────────────────────────────────
  static const String wallet = 'Wallet';
  static const String walletBalance = 'Wallet Balance';
  static const String addMoney = 'Add Money';
  static const String withdraw = 'Withdraw';
  static const String selectAmount = 'Select Amount';
  static const String customAmount = 'Custom Amount';

  // ─── Profile ───────────────────────────────────────────────
  static const String profile = 'Profile';
  static const String settings = 'Settings';
  static const String kycStatus = 'KYC Status';
  static const String verified = 'Verified';
  static const String pendingKyc = 'Pending';
  static const String linkedAccounts = 'Linked Bank Accounts';
  static const String manageUpiIds = 'Manage UPI IDs';
  static const String changeUpiPin = 'Change UPI PIN';
  static const String notifications = 'Notifications';
  static const String language = 'Language';
  static const String darkMode = 'Dark Mode';
  static const String appLock = 'App Lock';
  static const String helpSupport = 'Help & Support';
  static const String logout = 'Logout';
  static const String logoutConfirm = 'Are you sure you want to logout?';

  // ─── Bill Payments ─────────────────────────────────────────
  static const String electricity = 'Electricity';
  static const String mobile = 'Mobile';
  static const String dth = 'DTH';
  static const String water = 'Water';
  static const String gas = 'Gas';
  static const String broadband = 'Broadband';

  // ─── Errors ────────────────────────────────────────────────
  static const String somethingWentWrong = 'Something went wrong';
  static const String noInternet = 'No internet connection';
  static const String sessionExpired = 'Session expired. Please login again.';
  static const String dailyLimitReached = 'Daily limit reached (₹1,00,000)';
  static const String txnLimitWarning = 'You have used 80% of your daily limit';
  static const String insufficientFunds = 'Insufficient funds';
  static const String invalidVpa = 'Invalid UPI ID';

  // ─── UPI Error Codes → User Messages ──────────────────────
  static const Map<String, String> upiErrors = {
    'U16': 'This UPI ID is not registered. Please check and try again.',
    'U30': 'Transaction limit exceeded. Try a smaller amount.',
    'U43': 'Transaction declined by your bank. Contact your bank.',
    'U69': 'Your bank is currently unavailable. Try after some time.',
    'U90': 'Transaction timed out. Please try again.',
    'ZM': 'Insufficient funds in your account.',
    'ZO': 'This transaction is not permitted by your bank.',
  };
}
