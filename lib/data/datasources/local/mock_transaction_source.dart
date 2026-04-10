import 'package:upi_pay_app/core/constants/app_constants.dart';
import 'package:upi_pay_app/data/models/transaction_model.dart';
import 'package:upi_pay_app/domain/entities/transaction_entity.dart';

/// Mock transaction data source — provides seed transaction history.
class MockTransactionSource {
  final List<TransactionModel> _transactions = [];

  MockTransactionSource() {
    _seedTransactions();
  }

  void _seedTransactions() {
    final now = DateTime.now();
    _transactions.addAll([
      TransactionModel(
        id: 'txn001', upiRefNo: '320456789001', amount: 500,
        type: TransactionType.debit, status: TransactionStatus.success,
        senderVpa: AppConstants.mockUserVpa, receiverVpa: 'rahul@oksbi',
        senderName: AppConstants.mockUserName, receiverName: 'Rahul Sharma',
        note: 'Dinner split', timestamp: now.subtract(const Duration(hours: 2)),
      ),
      TransactionModel(
        id: 'txn002', upiRefNo: '320456789002', amount: 1200,
        type: TransactionType.credit, status: TransactionStatus.success,
        senderVpa: 'priya@okaxis', receiverVpa: AppConstants.mockUserVpa,
        senderName: 'Priya Patel', receiverName: AppConstants.mockUserName,
        timestamp: now.subtract(const Duration(hours: 5)),
      ),
      TransactionModel(
        id: 'txn003', upiRefNo: '320456789003', amount: 349,
        type: TransactionType.debit, status: TransactionStatus.success,
        senderVpa: AppConstants.mockUserVpa, receiverVpa: 'swiggy@paytm',
        senderName: AppConstants.mockUserName, receiverName: 'Swiggy',
        note: 'Food order', timestamp: now.subtract(const Duration(hours: 8)),
      ),
      TransactionModel(
        id: 'txn004', upiRefNo: '320456789004', amount: 2000,
        type: TransactionType.debit, status: TransactionStatus.failed,
        senderVpa: AppConstants.mockUserVpa, receiverVpa: 'amit@ybl',
        senderName: AppConstants.mockUserName, receiverName: 'Amit Kumar',
        errorCode: 'ZM', errorMessage: 'Insufficient funds in your account.',
        timestamp: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      TransactionModel(
        id: 'txn005', upiRefNo: '320456789005', amount: 45000,
        type: TransactionType.credit, status: TransactionStatus.success,
        senderVpa: 'company@okhdfcbank', receiverVpa: AppConstants.mockUserVpa,
        senderName: 'TechCorp India', receiverName: AppConstants.mockUserName,
        note: 'Salary APR', timestamp: now.subtract(const Duration(days: 1, hours: 10)),
      ),
      TransactionModel(
        id: 'txn006', upiRefNo: '320456789006', amount: 1599,
        type: TransactionType.debit, status: TransactionStatus.success,
        senderVpa: AppConstants.mockUserVpa, receiverVpa: 'amazon@okicici',
        senderName: AppConstants.mockUserName, receiverName: 'Amazon',
        note: 'Earphones', timestamp: now.subtract(const Duration(days: 2)),
      ),
      TransactionModel(
        id: 'txn007', upiRefNo: '320456789007', amount: 750,
        type: TransactionType.credit, status: TransactionStatus.pending,
        senderVpa: 'vikash@ybl', receiverVpa: AppConstants.mockUserVpa,
        senderName: 'Vikash Singh', receiverName: AppConstants.mockUserName,
        timestamp: now.subtract(const Duration(days: 2, hours: 5)),
      ),
      TransactionModel(
        id: 'txn008', upiRefNo: '320456789008', amount: 649,
        type: TransactionType.debit, status: TransactionStatus.success,
        senderVpa: AppConstants.mockUserVpa, receiverVpa: 'netflix@okaxis',
        senderName: AppConstants.mockUserName, receiverName: 'Netflix',
        note: 'Subscription', timestamp: now.subtract(const Duration(days: 3)),
      ),
      TransactionModel(
        id: 'txn009', upiRefNo: '320456789009', amount: 425,
        type: TransactionType.debit, status: TransactionStatus.success,
        senderVpa: AppConstants.mockUserVpa, receiverVpa: 'zomato@paytm',
        senderName: AppConstants.mockUserName, receiverName: 'Zomato',
        note: 'Lunch', timestamp: now.subtract(const Duration(days: 4)),
      ),
      TransactionModel(
        id: 'txn010', upiRefNo: '320456789010', amount: 15000,
        type: TransactionType.debit, status: TransactionStatus.success,
        senderVpa: AppConstants.mockUserVpa, receiverVpa: 'landlord@oksbi',
        senderName: AppConstants.mockUserName, receiverName: 'Rent - Sharma Ji',
        note: 'April rent', timestamp: now.subtract(const Duration(days: 5)),
      ),
      TransactionModel(
        id: 'txn011', upiRefNo: '320456789011', amount: 3500,
        type: TransactionType.credit, status: TransactionStatus.success,
        senderVpa: 'freelance@okaxis', receiverVpa: AppConstants.mockUserVpa,
        senderName: 'DesignHub', receiverName: AppConstants.mockUserName,
        note: 'Freelance payment', timestamp: now.subtract(const Duration(days: 6)),
      ),
      TransactionModel(
        id: 'txn012', upiRefNo: '320456789012', amount: 299,
        type: TransactionType.debit, status: TransactionStatus.success,
        senderVpa: AppConstants.mockUserVpa, receiverVpa: 'spotify@ybl',
        senderName: AppConstants.mockUserName, receiverName: 'Spotify',
        note: 'Premium', timestamp: now.subtract(const Duration(days: 7)),
      ),
      TransactionModel(
        id: 'txn013', upiRefNo: '320456789013', amount: 800,
        type: TransactionType.debit, status: TransactionStatus.failed,
        senderVpa: AppConstants.mockUserVpa, receiverVpa: 'unknown@upi',
        senderName: AppConstants.mockUserName, receiverName: 'Unknown User',
        errorCode: 'U16', errorMessage: 'This UPI ID is not registered.',
        timestamp: now.subtract(const Duration(days: 8)),
      ),
      TransactionModel(
        id: 'txn014', upiRefNo: '320456789014', amount: 5000,
        type: TransactionType.credit, status: TransactionStatus.success,
        senderVpa: 'dad@oksbi', receiverVpa: AppConstants.mockUserVpa,
        senderName: 'Papa', receiverName: AppConstants.mockUserName,
        note: 'Pocket money 💰', timestamp: now.subtract(const Duration(days: 10)),
      ),
      TransactionModel(
        id: 'txn015', upiRefNo: '320456789015', amount: 1999,
        type: TransactionType.debit, status: TransactionStatus.success,
        senderVpa: AppConstants.mockUserVpa, receiverVpa: 'flipkart@okaxis',
        senderName: AppConstants.mockUserName, receiverName: 'Flipkart',
        note: 'Phone case', timestamp: now.subtract(const Duration(days: 12)),
      ),
    ]);
  }

  /// Get transactions with filtering and pagination.
  Future<List<TransactionModel>> getTransactions({
    int page = 1,
    int pageSize = 20,
    TransactionStatus? statusFilter,
    TransactionType? typeFilter,
    String? searchQuery,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    var filtered = List<TransactionModel>.from(_transactions);

    // Apply filters
    if (statusFilter != null) {
      filtered = filtered.where((t) => t.status == statusFilter).toList();
    }
    if (typeFilter != null) {
      filtered = filtered.where((t) => t.type == typeFilter).toList();
    }
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      filtered = filtered.where((t) =>
        t.receiverName.toLowerCase().contains(q) ||
        t.senderName.toLowerCase().contains(q) ||
        t.receiverVpa.toLowerCase().contains(q) ||
        t.senderVpa.toLowerCase().contains(q) ||
        t.amount.toString().contains(q)
      ).toList();
    }

    // Sort by date (newest first)
    filtered.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    // Paginate
    final start = (page - 1) * pageSize;
    if (start >= filtered.length) return [];
    final end = (start + pageSize).clamp(0, filtered.length);
    return filtered.sublist(start, end);
  }

  /// Get a single transaction by ID.
  Future<TransactionModel?> getTransactionById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _transactions.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Add a new transaction.
  Future<void> addTransaction(TransactionModel transaction) async {
    _transactions.insert(0, transaction);
  }
}
