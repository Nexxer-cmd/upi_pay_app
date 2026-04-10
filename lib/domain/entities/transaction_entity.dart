import 'package:equatable/equatable.dart';

/// Domain entity representing a UPI transaction.
class TransactionEntity extends Equatable {
  final String id;
  final String upiRefNo;
  final double amount;
  final TransactionType type;
  final TransactionStatus status;
  final String senderVpa;
  final String receiverVpa;
  final String senderName;
  final String receiverName;
  final String? note;
  final DateTime timestamp;
  final String? errorCode;
  final String? errorMessage;

  const TransactionEntity({
    required this.id,
    required this.upiRefNo,
    required this.amount,
    required this.type,
    required this.status,
    required this.senderVpa,
    required this.receiverVpa,
    required this.senderName,
    required this.receiverName,
    this.note,
    required this.timestamp,
    this.errorCode,
    this.errorMessage,
  });

  /// Signed amount: negative for debits, positive for credits
  double get signedAmount => type == TransactionType.debit ? -amount : amount;

  /// Whether transaction is incoming
  bool get isCredit => type == TransactionType.credit;

  @override
  List<Object?> get props => [
        id,
        upiRefNo,
        amount,
        type,
        status,
        senderVpa,
        receiverVpa,
        timestamp,
      ];
}

enum TransactionType { credit, debit }

enum TransactionStatus { success, failed, pending }
