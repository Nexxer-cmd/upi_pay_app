import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upi_pay_app/core/theme/app_theme.dart';
import 'package:upi_pay_app/core/router/app_router.dart';
import 'package:upi_pay_app/core/constants/app_constants.dart';
import 'package:upi_pay_app/providers/theme_provider.dart';
import 'package:upi_pay_app/providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style for dark theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0A0A0F),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    const ProviderScope(
      child: UpiPayApp(),
    ),
  );
}

/// Root widget — wraps MaterialApp.router with Riverpod.
/// Includes session timeout via GestureDetector + Timer.
class UpiPayApp extends ConsumerStatefulWidget {
  const UpiPayApp({super.key});

  @override
  ConsumerState<UpiPayApp> createState() => _UpiPayAppState();
}

class _UpiPayAppState extends ConsumerState<UpiPayApp> {
  Timer? _sessionTimer;

  @override
  void initState() {
    super.initState();
    _resetSessionTimer();
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    super.dispose();
  }

  /// Reset the session timeout.
  /// After 5 minutes of inactivity, log the user out.
  void _resetSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer(AppConstants.sessionTimeout, () {
      // Only logout if currently authenticated
      final authState = ref.read(authProvider);
      if (authState.isAuthenticated) {
        ref.read(authProvider.notifier).logout();
        // Navigate to login — GoRouter will handle this
        AppRouter.router.goNamed(AppRouter.login);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);

    // Wrap in GestureDetector to reset session timer on any interaction
    return GestureDetector(
      onTap: _resetSessionTimer,
      onPanDown: (_) => _resetSessionTimer(),
      onPanUpdate: (_) => _resetSessionTimer(),
      behavior: HitTestBehavior.translucent,
      child: MaterialApp.router(
        title: 'UPI Pay',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
