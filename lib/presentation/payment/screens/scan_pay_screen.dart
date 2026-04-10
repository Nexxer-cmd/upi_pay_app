import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:upi_pay_app/core/constants/app_colors.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';

/// QR Scanner screen — camera-based scan with overlay.
class ScanPayScreen extends StatelessWidget {
  const ScanPayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text(AppStrings.scanAndPay),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on_rounded),
            onPressed: () {},
            tooltip: AppStrings.torch,
          ),
          IconButton(
            icon: const Icon(Icons.photo_library_rounded),
            onPressed: () {},
            tooltip: AppStrings.galleryPick,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Camera placeholder
          Container(
            color: AppColors.bgPrimary,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Scan frame
                  Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppColors.accent1.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Corner accents
                        ..._buildCorners(),
                        // Center icon
                        const Center(
                          child: Icon(
                            Icons.qr_code_scanner_rounded,
                            color: AppColors.accent1,
                            size: 64,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    AppStrings.scanQrSubtitle,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '📷 Camera requires device/emulator with camera',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCorners() {
    return [
      // Top-left
      Positioned(
        top: 0, left: 0,
        child: Container(
          width: 40, height: 40,
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.accent1, width: 4),
              left: BorderSide(color: AppColors.accent1, width: 4),
            ),
            borderRadius: BorderRadius.only(topLeft: Radius.circular(24)),
          ),
        ),
      ),
      // Top-right
      Positioned(
        top: 0, right: 0,
        child: Container(
          width: 40, height: 40,
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.accent1, width: 4),
              right: BorderSide(color: AppColors.accent1, width: 4),
            ),
            borderRadius: BorderRadius.only(topRight: Radius.circular(24)),
          ),
        ),
      ),
      // Bottom-left
      Positioned(
        bottom: 0, left: 0,
        child: Container(
          width: 40, height: 40,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.accent1, width: 4),
              left: BorderSide(color: AppColors.accent1, width: 4),
            ),
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24)),
          ),
        ),
      ),
      // Bottom-right
      Positioned(
        bottom: 0, right: 0,
        child: Container(
          width: 40, height: 40,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.accent1, width: 4),
              right: BorderSide(color: AppColors.accent1, width: 4),
            ),
            borderRadius: BorderRadius.only(bottomRight: Radius.circular(24)),
          ),
        ),
      ),
    ];
  }
}
