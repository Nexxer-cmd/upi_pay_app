import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upi_pay_app/data/datasources/local/mock_transaction_source.dart';
import 'package:upi_pay_app/data/repositories/transaction_repository_impl.dart';
import 'package:upi_pay_app/domain/entities/transaction_entity.dart';
import 'package:upi_pay_app/domain/repositories/transaction_repository.dart';

// ─── Data Source ───────────────────────────────────────────
final mockTransactionSourceProvider = Provider<MockTransactionSource>((ref) {
  return MockTransactionSource();
});

// ─── Repository ───────────────────────────────────────────
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepositoryImpl(ref.read(mockTransactionSourceProvider));
});

// ─── Transaction List State ───────────────────────────────

class TransactionListState {
  final List<TransactionEntity> transactions;
  final bool isLoading;
  final bool hasMore;
  final int currentPage;
  final String? error;
  final String? searchQuery;
  final String filter; // 'all' | 'sent' | 'received' | 'failed'

  const TransactionListState({
    this.transactions = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.currentPage = 1,
    this.error,
    this.searchQuery,
    this.filter = 'all',
  });

  TransactionListState copyWith({
    List<TransactionEntity>? transactions,
    bool? isLoading,
    bool? hasMore,
    int? currentPage,
    String? error,
    String? searchQuery,
    String? filter,
  }) {
    return TransactionListState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
    );
  }
}

class TransactionNotifier extends StateNotifier<TransactionListState> {
  final TransactionRepository _repository;

  TransactionNotifier(this._repository) : super(const TransactionListState()) {
    loadTransactions();
  }

  Future<void> loadTransactions({bool refresh = false}) async {
    if (state.isLoading) return;

    final page = refresh ? 1 : state.currentPage;
    state = state.copyWith(isLoading: true, error: null);

    // Map filter to type/status
    TransactionType? typeFilter;
    TransactionStatus? statusFilter;
    switch (state.filter) {
      case 'sent':
        typeFilter = TransactionType.debit;
        break;
      case 'received':
        typeFilter = TransactionType.credit;
        break;
      case 'failed':
        statusFilter = TransactionStatus.failed;
        break;
    }

    final result = await _repository.getTransactions(
      page: page,
      pageSize: 20,
      statusFilter: statusFilter,
      typeFilter: typeFilter,
      searchQuery: state.searchQuery,
    );

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (txns) {
        final allTxns = refresh ? txns : [...state.transactions, ...txns];
        state = state.copyWith(
          isLoading: false,
          transactions: allTxns,
          currentPage: page + 1,
          hasMore: txns.length >= 20,
        );
      },
    );
  }

  void setFilter(String filter) {
    state = state.copyWith(filter: filter, transactions: [], currentPage: 1);
    loadTransactions(refresh: true);
  }

  void setSearch(String query) {
    state = state.copyWith(searchQuery: query, transactions: [], currentPage: 1);
    loadTransactions(refresh: true);
  }

  void loadMore() {
    if (state.hasMore && !state.isLoading) {
      loadTransactions();
    }
  }
}

final transactionProvider =
    StateNotifierProvider<TransactionNotifier, TransactionListState>((ref) {
  return TransactionNotifier(ref.read(transactionRepositoryProvider));
});

// ─── Single Transaction Provider ──────────────────────────
final transactionDetailProvider =
    FutureProvider.family<TransactionEntity?, String>((ref, id) async {
  final repo = ref.read(transactionRepositoryProvider);
  final result = await repo.getTransactionById(id);
  return result.fold((_) => null, (txn) => txn);
});
