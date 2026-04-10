import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upi_pay_app/core/constants/app_colors.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';
import 'package:upi_pay_app/core/utils/formatters.dart';
import 'package:upi_pay_app/core/router/app_router.dart';
import 'package:upi_pay_app/domain/entities/transaction_entity.dart';
import 'package:upi_pay_app/presentation/common/widgets/shimmer_widget.dart';
import 'package:upi_pay_app/providers/transaction_provider.dart';

/// Transaction history screen — wired to providers with pagination.
class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState
    extends ConsumerState<TransactionHistoryScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Set up infinite scroll listener
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        ref.read(transactionProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final txnState = ref.watch(transactionProvider);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text(AppStrings.transactions),
        backgroundColor: AppColors.bgPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: AppStrings.searchHint,
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.textTertiary),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.tune_rounded,
                      color: AppColors.textTertiary),
                  onPressed: _showFilterSheet,
                ),
              ),
              onChanged: (query) {
                ref.read(transactionProvider.notifier).setSearch(query);
              },
            ),
          ),
          const SizedBox(height: 12),

          // Filter chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildFilterChip(AppStrings.all, 'all', txnState.filter),
                _buildFilterChip(AppStrings.sent, 'sent', txnState.filter),
                _buildFilterChip(
                    AppStrings.received, 'received', txnState.filter),
                _buildFilterChip(AppStrings.failed, 'failed', txnState.filter),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Transaction list
          Expanded(
            child: txnState.isLoading && txnState.transactions.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: ShimmerWidget.transactionList(count: 8),
                  )
                : txnState.transactions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.receipt_long_rounded,
                                size: 64, color: AppColors.textTertiary),
                            const SizedBox(height: 16),
                            Text(
                              AppStrings.noTransactions,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          ref
                              .read(transactionProvider.notifier)
                              .loadTransactions(refresh: true);
                        },
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: txnState.transactions.length +
                              (txnState.hasMore ? 1 : 0),
                          itemBuilder: (_, index) {
                            if (index == txnState.transactions.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.accent1,
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            }

                            final txn = txnState.transactions[index];

                            // Show date header for first item or date change
                            Widget? dateHeader;
                            final txnDate =
                                Formatters.formatRelativeDate(txn.timestamp);
                            if (index == 0 ||
                                Formatters.formatRelativeDate(txnState
                                        .transactions[index - 1].timestamp) !=
                                    txnDate) {
                              dateHeader = Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  txnDate,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                          color: AppColors.textTertiary,
                                          fontWeight: FontWeight.w600),
                                ),
                              );
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (dateHeader != null) dateHeader,
                                _buildTxnItem(txn),
                              ],
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, String currentFilter) {
    final isActive = currentFilter == value;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        ref.read(transactionProvider.notifier).setFilter(value);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.accent1 : AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isActive ? AppColors.accent1 : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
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
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (isFailed
                        ? AppColors.danger
                        : isCredit
                            ? AppColors.success
                            : AppColors.accent1)
                    .withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  isCredit
                      ? txn.senderName.isNotEmpty
                          ? txn.senderName[0]
                          : '?'
                      : txn.receiverName.isNotEmpty
                          ? txn.receiverName[0]
                          : '?',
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      isCredit ? txn.senderName : txn.receiverName,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    Formatters.formatTime(txn.timestamp),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textTertiary),
                  ),
                ],
              ),
            ),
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
                        fontWeight: FontWeight.w600),
                ),
                if (isFailed || isPending) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: (isFailed ? AppColors.danger : AppColors.warning)
                          .withOpacity(0.1),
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

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final currentFilter = ref.read(transactionProvider).filter;
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.filterBy,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 20),
              ...[
                {'label': 'All Transactions', 'value': 'all'},
                {'label': 'Sent (Debits)', 'value': 'sent'},
                {'label': 'Received (Credits)', 'value': 'received'},
                {'label': 'Failed', 'value': 'failed'},
              ].map(
                (f) => ListTile(
                  title: Text(f['label']!),
                  leading: Radio<String>(
                    value: f['value']!,
                    groupValue: currentFilter,
                    onChanged: (v) {
                      ref
                          .read(transactionProvider.notifier)
                          .setFilter(v!);
                      Navigator.pop(context);
                    },
                    activeColor: AppColors.accent1,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
