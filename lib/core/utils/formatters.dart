import 'package:intl/intl.dart';

/// Indian-locale formatters for currency, dates, and phone numbers.
class Formatters {
  Formatters._();

  // ─── Currency ──────────────────────────────────────────────

  /// Indian number system: ₹1,23,456.78
  static String formatCurrency(double amount, {bool showSymbol = true}) {
    // Indian numbering system formatter
    final formatted = _formatIndianNumber(amount);
    return showSymbol ? '₹$formatted' : formatted;
  }

  /// Format Indian numbering: 1,23,45,678
  static String _formatIndianNumber(double amount) {
    final isNeg = amount < 0;
    final abs = amount.abs();
    final intPart = abs.truncate();
    final decPart = abs - intPart;

    String intStr = intPart.toString();
    String result = '';

    if (intStr.length <= 3) {
      result = intStr;
    } else {
      // Last 3 digits
      result = intStr.substring(intStr.length - 3);
      intStr = intStr.substring(0, intStr.length - 3);

      // Group remaining in pairs
      while (intStr.length > 2) {
        result = '${intStr.substring(intStr.length - 2)},$result';
        intStr = intStr.substring(0, intStr.length - 2);
      }
      if (intStr.isNotEmpty) {
        result = '$intStr,$result';
      }
    }

    // Add decimal if not whole
    if (decPart > 0) {
      final decStr = decPart.toStringAsFixed(2).substring(2);
      result = '$result.$decStr';
    }

    return isNeg ? '-$result' : result;
  }

  /// Compact currency format: ₹25.7K, ₹1.5L
  static String formatCompact(double amount) {
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(1)}Cr';
    } else if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '₹${amount.toStringAsFixed(0)}';
  }

  // ─── Dates ─────────────────────────────────────────────────

  /// DD/MM/YYYY (Indian standard)
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// DD MMM YYYY (display)
  static String formatDateDisplay(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  /// DD MMM YYYY, hh:mm a
  static String formatDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  /// hh:mm a (time only)
  static String formatTime(DateTime date) {
    return DateFormat('hh:mm a').format(date);
  }

  /// Relative date label for transaction grouping
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateDay = DateTime(date.year, date.month, date.day);

    final diff = today.difference(dateDay).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('dd MMM yyyy').format(date);
  }

  // ─── Phone ─────────────────────────────────────────────────

  /// Format phone: +91 98765 43210
  static String formatPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^\d]'), '');
    final last10 = digits.length > 10 ? digits.substring(digits.length - 10) : digits;

    if (last10.length == 10) {
      return '+91 ${last10.substring(0, 5)} ${last10.substring(5)}';
    }
    return phone;
  }

  /// Mask phone: +91 ••••• 43210
  static String maskPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^\d]'), '');
    final last10 = digits.length > 10 ? digits.substring(digits.length - 10) : digits;

    if (last10.length == 10) {
      return '+91 ••••• ${last10.substring(5)}';
    }
    return phone;
  }

  // ─── VPA ───────────────────────────────────────────────────

  /// Mask VPA: ar***@okaxis
  static String maskVpa(String vpa) {
    final parts = vpa.split('@');
    if (parts.length != 2) return vpa;

    final username = parts[0];
    if (username.length <= 2) return vpa;

    final masked = '${username.substring(0, 2)}${'•' * (username.length - 2)}';
    return '$masked@${parts[1]}';
  }

  // ─── Transaction ID ────────────────────────────────────────

  /// Short transaction ID display
  static String formatTxnId(String txnId) {
    if (txnId.length <= 12) return txnId;
    return '${txnId.substring(0, 4)}...${txnId.substring(txnId.length - 4)}';
  }

  // ─── Timer ─────────────────────────────────────────────────

  /// Format seconds to MM:SS
  static String formatTimer(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  /// Format countdown for PIN lock
  static String formatCountdown(Duration duration) {
    final hours = duration.inHours;
    final mins = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${mins}m';
    }
    return '${mins}m';
  }
}
