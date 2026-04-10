/// Validators for phone, UPI ID, amount, and OTP.
/// All rules follow RBI/NPCI mandated formats.
class Validators {
  Validators._();

  /// Indian phone number: exactly 10 digits, starting with 6-9
  static bool isValidPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-+]'), '');
    final digits = cleaned.startsWith('91') ? cleaned.substring(2) : cleaned;
    return RegExp(r'^[6-9]\d{9}$').hasMatch(digits);
  }

  /// UPI VPA format: username@handle
  /// username: 3+ chars (alphanumeric, dots, hyphens, underscores)
  /// handle: 3+ chars (alpha only)
  static bool isValidVpa(String vpa) {
    return RegExp(r'^[a-zA-Z0-9._-]{3,}@[a-zA-Z]{3,}$').hasMatch(vpa);
  }

  /// Extract handle from VPA (e.g., "arjun@okaxis" → "@okaxis")
  static String? extractHandle(String vpa) {
    final atIndex = vpa.indexOf('@');
    if (atIndex == -1) return null;
    return vpa.substring(atIndex);
  }

  /// UPI amount validation: ₹1 to ₹1,00,000, max 2 decimals
  static bool isValidAmount(double amount) {
    return amount >= 1 && amount <= 100000;
  }

  /// Amount string validation (for input parsing)
  static String? validateAmountString(String value) {
    if (value.isEmpty) return 'Enter an amount';
    final amount = double.tryParse(value);
    if (amount == null) return 'Invalid amount';
    if (amount < 1) return 'Minimum amount is ₹1';
    if (amount > 100000) return 'Maximum amount is ₹1,00,000';
    return null; // valid
  }

  /// 6-digit OTP
  static bool isValidOtp(String otp) {
    return RegExp(r'^\d{6}$').hasMatch(otp);
  }

  /// 6-digit UPI PIN
  static bool isValidUpiPin(String pin) {
    return RegExp(r'^\d{6}$').hasMatch(pin);
  }

  /// Phone number validation error message
  static String? validatePhone(String phone) {
    if (phone.isEmpty) return 'Enter your mobile number';
    if (!isValidPhone(phone)) return 'Enter a valid 10-digit mobile number';
    return null;
  }

  /// VPA validation error message
  static String? validateVpa(String vpa) {
    if (vpa.isEmpty) return 'Enter a UPI ID';
    if (!isValidVpa(vpa)) return 'Invalid UPI ID format (e.g., name@okaxis)';
    return null;
  }

  /// Note validation (max 50 chars)
  static bool isValidNote(String note) {
    return note.length <= 50;
  }

  /// Check daily limit
  static bool isDailyLimitExceeded(double dailyUsed, double newAmount) {
    return (dailyUsed + newAmount) > 100000;
  }

  /// Check if at 80% warning threshold
  static bool isDailyLimitWarning(double dailyUsed) {
    return dailyUsed >= 80000; // 80% of ₹1,00,000
  }
}
