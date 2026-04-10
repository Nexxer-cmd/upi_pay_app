import 'package:flutter/material.dart';

/// Useful extensions for BuildContext, String, and Number types.

// ─── BuildContext Extensions ────────────────────────────────

extension ContextExtensions on BuildContext {
  /// Theme shortcuts
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// MediaQuery shortcuts
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  EdgeInsets get padding => MediaQuery.of(this).padding;
  double get bottomInset => MediaQuery.of(this).viewInsets.bottom;

  /// Snackbar helper
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Show a success snackbar with green accent
  void showSuccess(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF22C55E),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ─── String Extensions ──────────────────────────────────────

extension StringExtensions on String {
  /// Capitalize first letter
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Check if string is a valid email
  bool get isEmail => RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);

  /// Check if string is numeric
  bool get isNumeric => double.tryParse(this) != null;

  /// Extract digits only
  String get digitsOnly => replaceAll(RegExp(r'[^\d]'), '');

  /// Truncate with ellipsis
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }
}

// ─── Number Extensions ──────────────────────────────────────

extension NumberExtensions on num {
  /// Convert to Duration (milliseconds)
  Duration get ms => Duration(milliseconds: toInt());

  /// Convert to Duration (seconds)
  Duration get seconds => Duration(seconds: toInt());

  /// Convert to Duration (minutes)
  Duration get minutes => Duration(minutes: toInt());

  /// Add SizedBox height
  SizedBox get height => SizedBox(height: toDouble());

  /// Add SizedBox width
  SizedBox get width => SizedBox(width: toDouble());
}

// ─── Widget Extensions ──────────────────────────────────────

extension WidgetExtensions on Widget {
  /// Wrap in Padding
  Widget padAll(double value) => Padding(
    padding: EdgeInsets.all(value),
    child: this,
  );

  Widget padH(double value) => Padding(
    padding: EdgeInsets.symmetric(horizontal: value),
    child: this,
  );

  Widget padV(double value) => Padding(
    padding: EdgeInsets.symmetric(vertical: value),
    child: this,
  );

  /// Wrap in Center
  Widget get centered => Center(child: this);

  /// Wrap in Expanded
  Widget get expanded => Expanded(child: this);

  /// Wrap in SliverToBoxAdapter
  Widget get sliver => SliverToBoxAdapter(child: this);
}

// ─── DateTime Extensions ────────────────────────────────────

extension DateTimeExtensions on DateTime {
  /// Check if same day as another date
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// Check if today
  bool get isToday => isSameDay(DateTime.now());

  /// Check if yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(yesterday);
  }
}
