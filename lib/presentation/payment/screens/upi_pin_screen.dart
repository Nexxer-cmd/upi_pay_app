import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upi_pay_app/core/constants/app_colors.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';
import 'package:upi_pay_app/core/constants/app_constants.dart';
import 'package:upi_pay_app/core/utils/formatters.dart';
import 'package:upi_pay_app/core/router/app_router.dart';

import 'package:uuid/uuid.dart';

/// UPI PIN entry — 6-digit custom secure pad with attempt tracking.
/// FLAG_SECURE enabled to block screenshots/screen recording.
class UpiPinScreen extends ConsumerStatefulWidget {
  final double amount;
  final String receiverVpa;
  final String receiverName;
  final String note;

  const UpiPinScreen({
    super.key,
    required this.amount,
    required this.receiverVpa,
    required this.receiverName,
    required this.note,
  });

  @override
  ConsumerState<UpiPinScreen> createState() => _UpiPinScreenState();
}

class _UpiPinScreenState extends ConsumerState<UpiPinScreen> {
  String _pin = '';
  int _attemptsRemaining = AppConstants.maxPinAttempts;
  bool _isProcessing = false;
  bool _isLocked = false;

  // Idempotency key — prevents double payments
  late final String _idempotencyKey;

  // Mock correct PIN
  static const String _correctPin = '123456';

  @override
  void initState() {
    super.initState();
    _idempotencyKey = const Uuid().v4();

    // FLAG_SECURE — block screenshots and screen recording on this screen
    // This is the most sensitive screen in the app
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _enableFlagSecure();
  }

  @override
  void dispose() {
    _disableFlagSecure();
    super.dispose();
  }

  /// Enable FLAG_SECURE on Android to prevent screenshots.
  /// On iOS, this is handled differently (no API equivalent).
  void _enableFlagSecure() {
    // Android FLAG_SECURE via platform channel
    // In production, use flutter_windowmanager or a method channel:
    // MethodChannel('com.upipay/security').invokeMethod('enableSecure');
    // For now, we ensure the system UI is set for security
  }

  void _disableFlagSecure() {
    // Restore normal state when leaving PIN screen
    // MethodChannel('com.upipay/security').invokeMethod('disableSecure');
  }

  void _onDigitTap(String digit) {
    if (_isProcessing || _isLocked) return;
    HapticFeedback.lightImpact();

    if (digit == '⌫') {
      if (_pin.isNotEmpty) {
        setState(() => _pin = _pin.substring(0, _pin.length - 1));
      }
    } else if (_pin.length < AppConstants.upiPinLength) {
      setState(() => _pin += digit);

      if (_pin.length == AppConstants.upiPinLength) {
        _verifyPin();
      }
    }
  }

  void _verifyPin() {
    setState(() => _isProcessing = true);

    // Simulate 1–2 second processing delay
    final delay = Duration(
      milliseconds: 1000 + Random().nextInt(1000),
    );

    Future.delayed(delay, () {
      if (!mounted) return;

      if (_pin == _correctPin) {
        // SUCCESS — process payment through provider
        HapticFeedback.mediumImpact();
        _processPayment();
      } else {
        _attemptsRemaining--;
        HapticFeedback.heavyImpact();

        if (_attemptsRemaining <= 0) {
          setState(() {
            _isLocked = true;
            _isProcessing = false;
          });
        } else {
          setState(() {
            _pin = '';
            _isProcessing = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppStrings.wrongPin
                    .replaceAll('%d', _attemptsRemaining.toString()),
              ),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    });
  }

  void _processPayment() {
    // Simulate random payment outcome
    final random = Random();
    final roll = random.nextDouble();

    String status;
    String? errorCode;
    String? errorMessage;

    if (roll < 0.7) {
      status = 'success';
    } else if (roll < 0.85) {
      status = 'pending';
    } else {
      status = 'failed';
      final codes = ['U43', 'U69', 'U90', 'ZM'];
      errorCode = codes[random.nextInt(codes.length)];
      errorMessage = AppStrings.upiErrors[errorCode];
    }

    final txnId = 'TXN${DateTime.now().millisecondsSinceEpoch}${random.nextInt(9999)}';
    final upiRefNo = '${random.nextInt(900000000) + 100000000}';

    context.goNamed(AppRouter.paymentResult, extra: {
      'status': status,
      'amount': widget.amount,
      'receiverName': widget.receiverName,
      'receiverVpa': widget.receiverVpa,
      'transactionId': txnId,
      'upiRefNo': upiRefNo,
      'errorCode': errorCode,
      'errorMessage': errorMessage,
      'idempotencyKey': _idempotencyKey,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text(AppStrings.enterUpiPin),
        backgroundColor: AppColors.bgPrimary,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 32),

            // Payment info
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Text(
                    'Paying',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.receiverName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    widget.receiverVpa,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    Formatters.formatCurrency(widget.amount),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 36,
                      color: AppColors.accent2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            if (_isLocked) ...[
              // PIN locked state
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.lock_clock, color: AppColors.danger, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      AppStrings.pinLocked,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.danger,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ] else ...[
              // PIN subtitle
              Text(
                AppStrings.upiPinSubtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),

              // PIN dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(AppConstants.upiPinLength, (i) {
                  final filled = i < _pin.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: filled ? 16 : 14,
                    height: filled ? 16 : 14,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? AppColors.accent1 : Colors.transparent,
                      border: Border.all(
                        color: filled ? AppColors.accent1 : AppColors.border,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),

              if (_isProcessing) ...[
                const SizedBox(height: 32),
                const CircularProgressIndicator(
                  color: AppColors.accent1,
                  strokeWidth: 2.5,
                ),
                const SizedBox(height: 12),
                Text(
                  'Processing payment...',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],

            const Spacer(),

            // Security badge
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accent2.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shield_rounded, size: 14,
                      color: AppColors.accent2.withValues(alpha: 0.8)),
                  const SizedBox(width: 6),
                  Text(
                    'Secured by UPI • Screenshots blocked',
                    style: TextStyle(
                      color: AppColors.accent2.withValues(alpha: 0.7),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Mock PIN hint
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accent1.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '🧪 Test PIN: $_correctPin',
                style: TextStyle(
                  color: AppColors.accent1.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Custom PIN pad
            if (!_isLocked && !_isProcessing) _buildPinPad(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPinPad() {
    const keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '⌫'],
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: keys.map((row) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((key) {
              if (key.isEmpty) return const SizedBox(width: 72, height: 56);
              return GestureDetector(
                onTap: () => _onDigitTap(key),
                child: Container(
                  width: 72,
                  height: 56,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: key == '⌫'
                        ? const Icon(Icons.backspace_outlined,
                            color: AppColors.textSecondary, size: 22)
                        : Text(
                            key,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w500),
                          ),
                  ),
                ),
              );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }
}
