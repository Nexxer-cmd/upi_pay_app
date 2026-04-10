import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upi_pay_app/core/constants/app_colors.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';
import 'package:upi_pay_app/core/utils/formatters.dart';
import 'package:upi_pay_app/core/utils/receipt_generator.dart';
import 'package:upi_pay_app/domain/entities/transaction_entity.dart';
import 'package:upi_pay_app/providers/transaction_provider.dart';

/// Transaction detail / receipt screen — wired to providers with PDF receipt.
class TransactionDetailScreen extends ConsumerWidget {
  final String transactionId;

  const TransactionDetailScreen({super.key, required this.transactionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txnAsync = ref.watch(transactionDetailProvider(transactionId));

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text(AppStrings.transactionDetail),
        backgroundColor: AppColors.bgPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: txnAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent1),
        ),
        error: (_, __) => Center(
          child: Text(
            'Transaction not found',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ),
        data: (txn) {
          if (txn == null) {
            return Center(
              child: Text(
                'Transaction not found',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            );
          }
          return _buildDetailView(context, txn);
        },
      ),
    );
  }

  Widget _buildDetailView(BuildContext context, TransactionEntity txn) {
    final statusColor = _getStatusColor(txn.status);
    final statusText = _getStatusText(txn.status);
    final statusIcon = _getStatusIcon(txn.status);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Status icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor.withValues(alpha: 0.12),
              ),
              child: Icon(statusIcon, color: statusColor, size: 40),
            ),
            const SizedBox(height: 16),
            Text(
              statusText,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: statusColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${txn.isCredit ? "+" : "-"}${Formatters.formatCurrency(txn.amount)}',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 36,
              ),
            ),
            const SizedBox(height: 32),

            // Details card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _buildRow(context, 'From', txn.senderName),
                  const Divider(color: AppColors.divider),
                  _buildRow(context, 'To', txn.receiverName),
                  const Divider(color: AppColors.divider),
                  _buildRow(context, 'UPI ID',
                      txn.isCredit ? txn.senderVpa : txn.receiverVpa),
                  const Divider(color: AppColors.divider),
                  _buildCopyRow(context, AppStrings.transactionId, txn.id),
                  const Divider(color: AppColors.divider),
                  _buildCopyRow(context, AppStrings.upiRefNo, txn.upiRefNo),
                  const Divider(color: AppColors.divider),
                  _buildRow(context, 'Date & Time',
                      Formatters.formatDateTime(txn.timestamp)),
                  if (txn.note != null && txn.note!.isNotEmpty) ...[
                    const Divider(color: AppColors.divider),
                    _buildRow(context, 'Note', txn.note!),
                  ],
                  if (txn.errorCode != null) ...[
                    const Divider(color: AppColors.divider),
                    _buildRow(context, 'Error', txn.errorMessage ?? txn.errorCode!),
                  ],
                ],
              ),
            ),

            const Spacer(),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _downloadReceipt(context, txn),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text('Download PDF'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareReceipt(context, txn),
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: const Text(AppStrings.shareReceipt),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => HapticFeedback.lightImpact(),
                icon: const Icon(Icons.flag_rounded, size: 18),
                label: const Text(AppStrings.raiseDispute),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: BorderSide(color: AppColors.danger.withValues(alpha: 0.3)),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _downloadReceipt(BuildContext context, TransactionEntity txn) {
    HapticFeedback.lightImpact();
    ReceiptGenerator.generateAndShare(txn);
  }

  void _shareReceipt(BuildContext context, TransactionEntity txn) {
    HapticFeedback.lightImpact();
    ReceiptGenerator.generateAndShare(txn);
  }

  Widget _buildRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary)),
          Flexible(
            child: Text(value,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _buildCopyRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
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
                const SnackBar(content: Text(AppStrings.copiedToClipboard)),
              );
            },
            child: Row(
              children: [
                Text(Formatters.formatTxnId(value),
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(width: 6),
                const Icon(Icons.copy_rounded,
                    size: 14, color: AppColors.textTertiary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(TransactionStatus status) {
    switch (status) {
      case TransactionStatus.success:
        return AppColors.success;
      case TransactionStatus.failed:
        return AppColors.danger;
      case TransactionStatus.pending:
        return AppColors.warning;
    }
  }

  String _getStatusText(TransactionStatus status) {
    switch (status) {
      case TransactionStatus.success:
        return 'Payment Successful';
      case TransactionStatus.failed:
        return 'Payment Failed';
      case TransactionStatus.pending:
        return 'Payment Pending';
    }
  }

  IconData _getStatusIcon(TransactionStatus status) {
    switch (status) {
      case TransactionStatus.success:
        return Icons.check_rounded;
      case TransactionStatus.failed:
        return Icons.close_rounded;
      case TransactionStatus.pending:
        return Icons.access_time_rounded;
    }
  }
}
