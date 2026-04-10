import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upi_pay_app/core/constants/app_colors.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';
import 'package:upi_pay_app/core/constants/app_constants.dart';
import 'package:upi_pay_app/core/utils/formatters.dart';
import 'package:upi_pay_app/core/router/app_router.dart';
import 'package:upi_pay_app/providers/auth_provider.dart';

/// OTP verification screen — wired to auth provider.
class OtpScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  const OtpScreen({super.key, required this.phoneNumber});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen>
    with SingleTickerProviderStateMixin {
  final List<TextEditingController> _controllers = List.generate(
    AppConstants.otpLength, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(
    AppConstants.otpLength, (_) => FocusNode());

  bool _isVerifying = false;
  String? _errorText;
  int _resendAttempt = 0;
  int _resendTimer = 0;
  Timer? _timer;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    _shakeController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 400));
    _shakeAnim = Tween<double>(begin: 0, end: 12).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) { c.dispose(); }
    for (final f in _focusNodes) { f.dispose(); }
    _timer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    if (_resendAttempt >= AppConstants.maxOtpResends) return;
    setState(() {
      _resendTimer = AppConstants.otpResendDelays[
          _resendAttempt.clamp(0, AppConstants.otpResendDelays.length - 1)];
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendTimer <= 0) {
        t.cancel();
      } else {
        setState(() => _resendTimer--);
      }
    });
  }

  void _resendOtp() {
    if (_resendTimer > 0 || _resendAttempt >= AppConstants.maxOtpResends) return;
    HapticFeedback.lightImpact();
    setState(() {
      _resendAttempt++;
      _errorText = null;
      for (final c in _controllers) { c.clear(); }
    });
    _focusNodes[0].requestFocus();
    _startResendTimer();
  }

  void _onOtpChanged(int index, String value) {
    if (_errorText != null) setState(() => _errorText = null);
    if (value.isNotEmpty && index < AppConstants.otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length == AppConstants.otpLength) {
      _verifyOtp(otp);
    }
  }

  void _onBackspace(int index) {
    if (_controllers[index].text.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  void _verifyOtp(String otp) async {
    setState(() => _isVerifying = true);
    HapticFeedback.mediumImpact();

    final success = await ref
        .read(authProvider.notifier)
        .verifyOtp(widget.phoneNumber, otp);

    if (!mounted) return;

    if (success) {
      // Navigate to home on success
      context.goNamed(AppRouter.home);
    } else {
      // Shake animation + error
      _shakeController.forward(from: 0);
      HapticFeedback.heavyImpact();
      setState(() {
        _isVerifying = false;
        _errorText = AppStrings.wrongOtp;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: AppColors.textPrimary,
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 32),

                // Title
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [AppColors.textPrimary, AppColors.accent1],
                  ).createShader(bounds),
                  child: Text(
                    AppStrings.otpTitle,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    text: '${AppStrings.otpSubtitle} ',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary),
                    children: [
                      TextSpan(
                        text: Formatters.formatPhone(widget.phoneNumber),
                        style: const TextStyle(
                          color: AppColors.accent1,
                          fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 48),

                // OTP fields with shake animation
                AnimatedBuilder(
                  animation: _shakeAnim,
                  builder: (_, child) {
                    return Transform.translate(
                      offset: Offset(
                        _shakeController.isAnimating
                            ? _shakeAnim.value *
                                ((_shakeController.value * 10).toInt().isOdd ? 1 : -1)
                            : 0,
                        0),
                      child: child,
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(AppConstants.otpLength, (i) {
                      final filled = _controllers[i].text.isNotEmpty;
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.9, end: 1.0),
                        duration: Duration(milliseconds: 200 + i * 50),
                        curve: Curves.easeOutBack,
                        builder: (_, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: SizedBox(
                          width: 50,
                          height: 60,
                          child: TextField(
                            controller: _controllers[i],
                            focusNode: _focusNodes[i],
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            keyboardType: TextInputType.number,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              contentPadding: EdgeInsets.zero,
                              filled: true,
                              fillColor: filled
                                  ? AppColors.accent1.withValues(alpha: 0.08)
                                  : AppColors.bgCard,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: _errorText != null
                                      ? AppColors.danger
                                      : filled
                                          ? AppColors.accent1.withValues(alpha: 0.4)
                                          : AppColors.border,
                                  width: filled ? 1.5 : 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: AppColors.accent1, width: 2),
                              ),
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly],
                            onChanged: (value) => _onOtpChanged(i, value),
                            onEditingComplete: () {
                              if (_controllers[i].text.isEmpty && i > 0) {
                                _onBackspace(i);
                              }
                            },
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                if (_errorText != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.danger, size: 16),
                      const SizedBox(width: 6),
                      Text(_errorText!,
                          style: const TextStyle(color: AppColors.danger, fontSize: 13)),
                    ],
                  ),
                ],

                const SizedBox(height: 32),

                // Resend
                Center(
                  child: _resendAttempt >= AppConstants.maxOtpResends
                      ? Text('Maximum resend attempts reached',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textTertiary))
                      : _resendTimer > 0
                          ? Text(
                              '${AppStrings.otpResendIn} ${Formatters.formatTimer(_resendTimer)}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textTertiary))
                          : GestureDetector(
                              onTap: _resendOtp,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: AppColors.accent1.withValues(alpha: 0.3)),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(AppStrings.otpResend,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: AppColors.accent1,
                                      fontWeight: FontWeight.w600)),
                              ),
                            ),
                ),

                if (_isVerifying) ...[
                  const SizedBox(height: 48),
                  const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.accent1, strokeWidth: 2.5)),
                ],

                const Spacer(),

                // Mock OTP hint
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.accent1.withValues(alpha: 0.08),
                          AppColors.accent2.withValues(alpha: 0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.accent1.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🧪', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Text(
                          'Test mode — Use OTP: ${AppStrings.mockOtp}',
                          style: TextStyle(
                            color: AppColors.accent1.withValues(alpha: 0.8),
                            fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
