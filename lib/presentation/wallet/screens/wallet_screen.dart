import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upi_pay_app/core/constants/app_colors.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';
import 'package:upi_pay_app/core/utils/formatters.dart';
import 'package:upi_pay_app/presentation/common/widgets/shimmer_widget.dart';
import 'package:upi_pay_app/providers/wallet_provider.dart';

/// Wallet screen — wired to wallet provider with live balance.
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  static const _amountChips = [100, 200, 500, 1000, 2000, 5000];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletState = ref.watch(walletProvider);

    // Listen for success/error messages
    ref.listen<WalletState>(walletProvider, (prev, next) {
      if (next.successMessage != null && next.successMessage != prev?.successMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMessage!),
            backgroundColor: AppColors.success,
          ),
        );
      }
      if (next.error != null && next.error != prev?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text(AppStrings.wallet),
        backgroundColor: AppColors.bgPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance card
            walletState.isLoading && walletState.wallet == null
                ? ShimmerWidget.balanceCard()
                : Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: AppColors.cardGradient,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.walletBalance,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          Formatters.formatCurrency(
                              walletState.wallet?.balance ?? 0),
                          style:
                              Theme.of(context).textTheme.displayLarge?.copyWith(
                                    fontSize: 36,
                                    color: AppColors.accent2,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        if (walletState.wallet != null)
                          Text(
                            'Updated ${Formatters.formatRelativeDate(walletState.wallet!.lastUpdated)}',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                          ),
                      ],
                    ),
                  ),
            const SizedBox(height: 32),

            // Add Money
            Text(AppStrings.addMoney,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text(AppStrings.selectAmount,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary)),
            const SizedBox(height: 12),

            // Amount chips
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _amountChips.map((amount) {
                return GestureDetector(
                  onTap: walletState.isLoading
                      ? null
                      : () {
                          HapticFeedback.mediumImpact();
                          ref
                              .read(walletProvider.notifier)
                              .addMoney(amount.toDouble());
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: walletState.isLoading
                          ? AppColors.bgCard.withValues(alpha: 0.5)
                          : AppColors.bgCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '₹$amount',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Withdraw section
            Text(AppStrings.withdraw,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.accent1.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.account_balance,
                            color: AppColors.accent1, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Axis Bank',
                              style: Theme.of(context).textTheme.titleMedium),
                          Text('••••  ••••  1234',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.textTertiary)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: walletState.isLoading
                          ? null
                          : () {
                              HapticFeedback.lightImpact();
                              _showWithdrawDialog(context, ref);
                            },
                      child: const Text('Withdraw to Bank'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showWithdrawDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Withdraw Amount'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: Theme.of(context).textTheme.titleMedium,
          decoration: const InputDecoration(
            prefixText: '₹ ',
            hintText: 'Enter amount',
            hintStyle: TextStyle(color: AppColors.textHint),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () {
              final amount = double.tryParse(controller.text);
              if (amount != null && amount > 0) {
                ref.read(walletProvider.notifier).withdraw(amount);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
  }
}
