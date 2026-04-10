import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:upi_pay_app/presentation/auth/screens/splash_screen.dart';
import 'package:upi_pay_app/presentation/auth/screens/login_screen.dart';
import 'package:upi_pay_app/presentation/auth/screens/otp_screen.dart';
import 'package:upi_pay_app/presentation/home/screens/home_screen.dart';
import 'package:upi_pay_app/presentation/payment/screens/send_money_screen.dart';
import 'package:upi_pay_app/presentation/payment/screens/scan_pay_screen.dart';
import 'package:upi_pay_app/presentation/payment/screens/receive_screen.dart';
import 'package:upi_pay_app/presentation/payment/screens/payment_result_screen.dart';
import 'package:upi_pay_app/presentation/payment/screens/upi_pin_screen.dart';
import 'package:upi_pay_app/presentation/transactions/screens/transaction_history_screen.dart';
import 'package:upi_pay_app/presentation/transactions/screens/transaction_detail_screen.dart';
import 'package:upi_pay_app/presentation/wallet/screens/wallet_screen.dart';
import 'package:upi_pay_app/presentation/profile/screens/profile_screen.dart';

/// App-wide routing configuration using GoRouter.
class AppRouter {
  AppRouter._();

  // Route names
  static const String splash = 'splash';
  static const String login = 'login';
  static const String otp = 'otp';
  static const String home = 'home';
  static const String sendMoney = 'send-money';
  static const String scanPay = 'scan-pay';
  static const String receive = 'receive';
  static const String upiPin = 'upi-pin';
  static const String paymentResult = 'payment-result';
  static const String transactionHistory = 'transaction-history';
  static const String transactionDetail = 'transaction-detail';
  static const String wallet = 'wallet';
  static const String profile = 'profile';

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      // ─── Splash ─────────────────────────────────────────
      GoRoute(
        path: '/',
        name: splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // ─── Auth ───────────────────────────────────────────
      GoRoute(
        path: '/login',
        name: login,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/otp',
        name: otp,
        pageBuilder: (context, state) {
          final phone = state.extra as String? ?? '';
          return _buildSlideTransition(
            state,
            OtpScreen(phoneNumber: phone),
          );
        },
      ),

      // ─── Home ───────────────────────────────────────────
      GoRoute(
        path: '/home',
        name: home,
        pageBuilder: (context, state) => _buildFadeTransition(
          state,
          const HomeScreen(),
        ),
      ),

      // ─── Payments ───────────────────────────────────────
      GoRoute(
        path: '/send-money',
        name: sendMoney,
        pageBuilder: (context, state) => _buildSlideUpTransition(
          state,
          const SendMoneyScreen(),
        ),
      ),
      GoRoute(
        path: '/scan-pay',
        name: scanPay,
        pageBuilder: (context, state) => _buildSlideUpTransition(
          state,
          const ScanPayScreen(),
        ),
      ),
      GoRoute(
        path: '/receive',
        name: receive,
        pageBuilder: (context, state) => _buildSlideUpTransition(
          state,
          const ReceiveScreen(),
        ),
      ),
      GoRoute(
        path: '/upi-pin',
        name: upiPin,
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return _buildSlideUpTransition(
            state,
            UpiPinScreen(
              amount: args['amount'] as double? ?? 0,
              receiverVpa: args['receiverVpa'] as String? ?? '',
              receiverName: args['receiverName'] as String? ?? '',
              note: args['note'] as String? ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: '/payment-result',
        name: paymentResult,
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return _buildFadeTransition(
            state,
            PaymentResultScreen(
              status: args['status'] as String? ?? 'failed',
              amount: args['amount'] as double? ?? 0,
              receiverName: args['receiverName'] as String? ?? '',
              receiverVpa: args['receiverVpa'] as String? ?? '',
              transactionId: args['transactionId'] as String? ?? '',
              upiRefNo: args['upiRefNo'] as String? ?? '',
              errorCode: args['errorCode'] as String?,
              errorMessage: args['errorMessage'] as String?,
            ),
          );
        },
      ),

      // ─── Transactions ──────────────────────────────────
      GoRoute(
        path: '/transactions',
        name: transactionHistory,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const TransactionHistoryScreen(),
        ),
      ),
      GoRoute(
        path: '/transaction/:id',
        name: transactionDetail,
        pageBuilder: (context, state) {
          final txnId = state.pathParameters['id'] ?? '';
          return _buildSlideTransition(
            state,
            TransactionDetailScreen(transactionId: txnId),
          );
        },
      ),

      // ─── Wallet ────────────────────────────────────────
      GoRoute(
        path: '/wallet',
        name: wallet,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const WalletScreen(),
        ),
      ),

      // ─── Profile ───────────────────────────────────────
      GoRoute(
        path: '/profile',
        name: profile,
        pageBuilder: (context, state) => _buildSlideTransition(
          state,
          const ProfileScreen(),
        ),
      ),
    ],
  );

  // ─── Page Transitions ──────────────────────────────────────

  /// Right-to-left slide (standard push)
  static CustomTransitionPage _buildSlideTransition(
    GoRouterState state,
    Widget child,
  ) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          )),
          child: child,
        );
      },
    );
  }

  /// Bottom-to-top slide (modals)
  static CustomTransitionPage _buildSlideUpTransition(
    GoRouterState state,
    Widget child,
  ) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 350),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.0, 1.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          )),
          child: child,
        );
      },
    );
  }

  /// Fade transition (home, results)
  static CustomTransitionPage _buildFadeTransition(
    GoRouterState state,
    Widget child,
  ) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}
