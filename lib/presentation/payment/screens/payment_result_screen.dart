import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:upi_pay_app/core/constants/app_colors.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';
import 'package:upi_pay_app/core/utils/formatters.dart';
import 'package:upi_pay_app/core/router/app_router.dart';

/// Payment result — confetti on success, shake on failed, pulse on pending.
class PaymentResultScreen extends StatefulWidget {
  final String status;
  final double amount;
  final String receiverName;
  final String receiverVpa;
  final String transactionId;
  final String upiRefNo;
  final String? errorCode;
  final String? errorMessage;

  const PaymentResultScreen({
    super.key,
    required this.status,
    required this.amount,
    required this.receiverName,
    required this.receiverVpa,
    required this.transactionId,
    required this.upiRefNo,
    this.errorCode,
    this.errorMessage,
  });

  @override
  State<PaymentResultScreen> createState() => _PaymentResultScreenState();
}

class _PaymentResultScreenState extends State<PaymentResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _iconController;
  late Animation<double> _iconScale;
  late AnimationController _contentController;
  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;

  // Confetti for success
  late ConfettiController _confettiController;

  // Shake for failure
  late AnimationController _shakeController;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();

    // Icon animation
    _iconController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));
    _iconScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.elasticOut));

    // Content fade-in
    _contentController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600));
    _contentFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOut));
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.1), end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _contentController, curve: Curves.easeOutCubic));

    // Confetti
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3));

    // Shake for failed
    _shakeController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 500));
    _shakeAnim = Tween<double>(begin: 0, end: 16).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn));

    // Staggered start
    _iconController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _contentController.forward();
    });

    // Status-specific effects
    if (widget.status == 'success') {
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _confettiController.play();
      });
    } else if (widget.status == 'failed') {
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _shakeController.forward();
      });
    }
  }

  @override
  void dispose() {
    _iconController.dispose();
    _contentController.dispose();
    _confettiController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const Spacer(flex: 2),

                    // Status icon
                    AnimatedBuilder(
                      animation: _shakeAnim,
                      builder: (_, child) {
                        final offset = _shakeController.isAnimating
                            ? _shakeAnim.value *
                                ((_shakeController.value * 10).toInt().isOdd ? 1 : -1)
                            : 0.0;
                        return Transform.translate(
                          offset: Offset(offset, 0),
                          child: child,
                        );
                      },
                      child: ScaleTransition(
                        scale: _iconScale,
                        child: _buildStatusIcon(),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Content with fade+slide
                    FadeTransition(
                      opacity: _contentFade,
                      child: SlideTransition(
                        position: _contentSlide,
                        child: Column(
                          children: [
                            // Status text
                            Text(
                              _statusTitle,
                              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                color: _statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Amount with gradient
                            ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                colors: widget.status == 'success'
                                    ? [AppColors.accent2, AppColors.success]
                                    : [AppColors.textPrimary, AppColors.textSecondary],
                              ).createShader(bounds),
                              child: Text(
                                Formatters.formatCurrency(widget.amount),
                                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('to ${widget.receiverName}',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: AppColors.textSecondary)),
                            Text(widget.receiverVpa,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textTertiary)),

                            if (widget.status == 'failed' &&
                                widget.errorMessage != null) ...[
                              const SizedBox(height: 20),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.danger.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: AppColors.danger.withValues(alpha: 0.2)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.info_outline,
                                        color: AppColors.danger, size: 20),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(widget.errorMessage!,
                                          style: const TextStyle(
                                              color: AppColors.danger, fontSize: 13)),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            if (widget.status == 'pending') ...[
                              const SizedBox(height: 20),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.warning.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.access_time,
                                        color: AppColors.warning, size: 20),
                                    SizedBox(width: 10),
                                    Expanded(
                                      child: Text(AppStrings.pendingMessage,
                                          style: TextStyle(
                                              color: AppColors.warning, fontSize: 13)),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 32),

                            // Transaction details
                            _buildDetailRow('Transaction ID',
                                Formatters.formatTxnId(widget.transactionId)),
                            if (widget.upiRefNo.isNotEmpty)
                              _buildDetailRow('UPI Ref No.', widget.upiRefNo),
                            _buildDetailRow('Date & Time',
                                Formatters.formatDateTime(DateTime.now())),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Action buttons
                    if (widget.status == 'failed') ...[
                      _buildGradientButton(
                        AppStrings.retry, () => context.pop()),
                      const SizedBox(height: 12),
                    ],

                    if (widget.status == 'success') ...[
                      _buildGradientButton(
                        '${AppStrings.shareReceipt} 📄', () {
                        HapticFeedback.lightImpact();
                      }),
                      const SizedBox(height: 12),
                    ],

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        onPressed: () => context.goNamed(AppRouter.home),
                        child: const Text(AppStrings.backToHome),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Confetti overlay for success
            if (widget.status == 'success')
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  colors: const [
                    AppColors.accent1,
                    AppColors.accent2,
                    AppColors.accentGold,
                    AppColors.success,
                    Color(0xFFFF6B6B),
                    Color(0xFF4ECDC4),
                  ],
                  numberOfParticles: 30,
                  gravity: 0.15,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradientButton(String text, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent1.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildStatusIcon() {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            _statusColor.withValues(alpha: 0.15),
            _statusColor.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(
            color: _statusColor.withValues(alpha: 0.4), width: 3),
        boxShadow: [
          BoxShadow(
            color: _statusColor.withValues(alpha: 0.2),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Icon(_statusIcon, color: _statusColor, size: 52),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textTertiary)),
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: value));
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(AppStrings.copiedToClipboard)));
            },
            child: Row(
              children: [
                Text(value,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textPrimary)),
                const SizedBox(width: 4),
                const Icon(Icons.copy_rounded,
                    size: 14, color: AppColors.textTertiary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String get _statusTitle {
    switch (widget.status) {
      case 'success': return AppStrings.paymentSuccess;
      case 'pending': return AppStrings.paymentPending;
      default: return AppStrings.paymentFailed;
    }
  }

  Color get _statusColor {
    switch (widget.status) {
      case 'success': return AppColors.success;
      case 'pending': return AppColors.warning;
      default: return AppColors.danger;
    }
  }

  IconData get _statusIcon {
    switch (widget.status) {
      case 'success': return Icons.check_rounded;
      case 'pending': return Icons.access_time_rounded;
      default: return Icons.close_rounded;
    }
  }
}
