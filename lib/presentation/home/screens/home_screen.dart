import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upi_pay_app/core/constants/app_colors.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';
import 'package:upi_pay_app/core/constants/app_constants.dart';
import 'package:upi_pay_app/core/utils/formatters.dart';
import 'package:upi_pay_app/core/router/app_router.dart';
import 'package:upi_pay_app/domain/entities/transaction_entity.dart';
import 'package:upi_pay_app/presentation/common/widgets/shimmer_widget.dart';
import 'package:upi_pay_app/providers/auth_provider.dart';
import 'package:upi_pay_app/providers/transaction_provider.dart';
import 'package:upi_pay_app/providers/wallet_provider.dart';

/// Home dashboard — the main hub after login.
/// Wired to auth, transaction, and wallet providers.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _balanceVisible = false;
  int _currentNav = 0;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final txnState = ref.watch(transactionProvider);
    final walletState = ref.watch(walletProvider);

    final userName = authState.user?.name ?? AppConstants.mockUserName;
    final userVpa = authState.user?.vpa ?? AppConstants.mockUserVpa;
    final balance = walletState.wallet?.balance ?? AppConstants.mockBalance;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                _buildHeader(userName, userVpa),
                const SizedBox(height: 24),
                walletState.isLoading
                    ? ShimmerWidget.balanceCard()
                    : _buildBalanceCard(balance),
                const SizedBox(height: 28),
                _buildQuickActions(),
                const SizedBox(height: 28),
                txnState.isLoading
                    ? _buildShimmerTransactions()
                    : _buildRecentTransactions(txnState.transactions),
                const SizedBox(height: 28),
                _buildBillPayments(),
                const SizedBox(height: 28),
                _buildOffersSection(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ─── Header ─────────────────────────────────────────────────
  Widget _buildHeader(String name, String vpa) {
    return Row(
      children: [
        // Avatar
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'A',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${AppStrings.greeting}, $name 👋',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 2),
            Text(
              vpa,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
        const Spacer(),
        // Notifications bell
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 22),
            color: AppColors.textSecondary,
            onPressed: () {
              HapticFeedback.lightImpact();
            },
          ),
        ),
      ],
    );
  }

  // ─── Balance Card (with glassmorphism fallback) ────────────
  Widget _buildBalanceCard(double balance) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _balanceVisible = !_balanceVisible);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          // Glassmorphism fallback — semi-transparent card
          color: const Color(0xFF1E1E2E).withValues(alpha: 0.85),
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.glassBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent1.withValues(alpha: 0.08),
              blurRadius: 40,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  AppStrings.balanceTitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _balanceVisible
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _balanceVisible
                  ? Text(
                      Formatters.formatCurrency(balance),
                      key: const ValueKey('balance'),
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : Row(
                      key: const ValueKey('hidden'),
                      children: List.generate(
                        6,
                        (_) => Container(
                          width: 12,
                          height: 12,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: const BoxDecoration(
                            color: AppColors.textTertiary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              _balanceVisible ? '' : AppStrings.tapToReveal,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Quick Actions ─────────────────────────────────────────
  Widget _buildQuickActions() {
    final actions = [
      _QuickAction(Icons.send_rounded, AppStrings.send, AppColors.accent1, () {
        context.pushNamed(AppRouter.sendMoney);
      }),
      _QuickAction(Icons.qr_code_rounded, AppStrings.receive, AppColors.accent2, () {
        context.pushNamed(AppRouter.receive);
      }),
      _QuickAction(Icons.qr_code_scanner_rounded, AppStrings.scan, AppColors.warning, () {
        context.pushNamed(AppRouter.scanPay);
      }),
      _QuickAction(Icons.receipt_long_rounded, AppStrings.history, AppColors.info, () {
        context.pushNamed(AppRouter.transactionHistory);
      }),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.quickActions, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: actions.map((a) => _buildActionButton(a)).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButton(_QuickAction action) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        action.onTap();
      },
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: action.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: action.color.withValues(alpha: 0.2),
              ),
            ),
            child: Icon(action.icon, color: action.color, size: 28),
          ),
          const SizedBox(height: 10),
          Text(
            action.label,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }

  // ─── Shimmer Transactions ──────────────────────────────────
  Widget _buildShimmerTransactions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.recentTransactions,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        ShimmerWidget.transactionList(count: 4),
      ],
    );
  }

  // ─── Recent Transactions (from provider) ───────────────────
  Widget _buildRecentTransactions(List<TransactionEntity> transactions) {
    // Show max 5 recent
    final recent = transactions.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.recentTransactions,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            GestureDetector(
              onTap: () => context.pushNamed(AppRouter.transactionHistory),
              child: Text(
                AppStrings.viewAll,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.accent1,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (recent.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                AppStrings.noTransactions,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          )
        else
          ...recent.map((txn) => _buildTxnItem(txn)),
      ],
    );
  }

  Widget _buildTxnItem(TransactionEntity txn) {
    final isCredit = txn.isCredit;
    final isFailed = txn.status == TransactionStatus.failed;
    final isPending = txn.status == TransactionStatus.pending;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        context.pushNamed(AppRouter.transactionDetail,
            pathParameters: {'id': txn.id});
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (isFailed
                    ? AppColors.danger
                    : isCredit
                        ? AppColors.success
                        : AppColors.accent1)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  isCredit
                      ? txn.senderName.isNotEmpty ? txn.senderName[0] : '?'
                      : txn.receiverName.isNotEmpty ? txn.receiverName[0] : '?',
                  style: TextStyle(
                    color: isFailed
                        ? AppColors.danger
                        : isCredit
                            ? AppColors.success
                            : AppColors.accent1,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Name + time
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCredit ? txn.senderName : txn.receiverName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Formatters.formatTime(txn.timestamp),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            // Amount + status
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isCredit ? "+" : "-"}${Formatters.formatCurrency(txn.amount)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: isFailed
                        ? AppColors.danger
                        : isCredit
                            ? AppColors.success
                            : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isFailed || isPending) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: (isFailed ? AppColors.danger : AppColors.warning)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isFailed ? 'Failed' : 'Pending',
                      style: TextStyle(
                        color: isFailed ? AppColors.danger : AppColors.warning,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Bill Payments ─────────────────────────────────────────
  Widget _buildBillPayments() {
    final bills = [
      const _BillItem(Icons.electrical_services_rounded, AppStrings.electricity,
          AppColors.warning),
      const _BillItem(Icons.phone_android_rounded, AppStrings.mobile, AppColors.accent1),
      const _BillItem(Icons.tv_rounded, AppStrings.dth, AppColors.info),
      const _BillItem(Icons.water_drop_rounded, AppStrings.water, AppColors.accent2),
      const _BillItem(Icons.local_fire_department_rounded, AppStrings.gas,
          AppColors.danger),
      const _BillItem(Icons.wifi_rounded, AppStrings.broadband, AppColors.accent1),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.billPayments, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemCount: bills.length,
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => HapticFeedback.lightImpact(),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: bills[i].color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(bills[i].icon, color: bills[i].color, size: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    bills[i].label,
                    style: Theme.of(context).textTheme.labelMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Offers Section ────────────────────────────────────────
  Widget _buildOffersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.offers, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final colors = [
                [AppColors.accent1, AppColors.accent2],
                [const Color(0xFFFF6B6B), const Color(0xFFFFA07A)],
                [const Color(0xFF4ECDC4), const Color(0xFF44B09E)],
              ];
              final labels = [
                '🎉 Get ₹50 cashback\non first payment',
                '💳 Link new bank\n& get ₹100 reward',
                '⭐ Refer & earn\n₹75 per friend',
              ];

              return Container(
                width: 220,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: colors[i],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      labels[i],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── Bottom Navigation ─────────────────────────────────────
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        border: Border(
          top: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentNav,
        onTap: (i) {
          HapticFeedback.lightImpact();
          setState(() => _currentNav = i);
          if (i == 1) context.pushNamed(AppRouter.transactionHistory);
          if (i == 2) context.pushNamed(AppRouter.wallet);
          if (i == 3) context.pushNamed(AppRouter.profile);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_rounded),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Wallet',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// ─── Helper Classes ─────────────────────────────────────────

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(this.icon, this.label, this.color, this.onTap);
}

class _BillItem {
  final IconData icon;
  final String label;
  final Color color;
  const _BillItem(this.icon, this.label, this.color);
}
