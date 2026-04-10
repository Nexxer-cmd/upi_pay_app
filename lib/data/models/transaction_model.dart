import 'package:upi_pay_app/domain/entities/transaction_entity.dart';

/// Data model for Transaction — extends entity with JSON serialization.
class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.upiRefNo,
    required super.amount,
    required super.type,
    required super.status,
    required super.senderVpa,
    required super.receiverVpa,
    required super.senderName,
    required super.receiverName,
    super.note,
    required super.timestamp,
    super.errorCode,
    super.errorMessage,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String? ?? '',
      upiRefNo: json['upi_ref_no'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      type: _parseType(json['type'] as String?),
      status: _parseStatus(json['status'] as String?),
      senderVpa: json['sender_vpa'] as String? ?? '',
      receiverVpa: json['receiver_vpa'] as String? ?? '',
      senderName: json['sender_name'] as String? ?? '',
      receiverName: json['receiver_name'] as String? ?? '',
      note: json['note'] as String?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      errorCode: json['error_code'] as String?,
      errorMessage: json['error_message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'upi_ref_no': upiRefNo,
      'amount': amount,
      'type': type.name,
      'status': status.name,
      'sender_vpa': senderVpa,
      'receiver_vpa': receiverVpa,
      'sender_name': senderName,
      'receiver_name': receiverName,
      'note': note,
      'timestamp': timestamp.toIso8601String(),
      'error_code': errorCode,
      'error_message': errorMessage,
    };
  }

  factory TransactionModel.fromEntity(TransactionEntity entity) {
    return TransactionModel(
      id: entity.id,
      upiRefNo: entity.upiRefNo,
      amount: entity.amount,
      type: entity.type,
      status: entity.status,
      senderVpa: entity.senderVpa,
      receiverVpa: entity.receiverVpa,
      senderName: entity.senderName,
      receiverName: entity.receiverName,
      note: entity.note,
      timestamp: entity.timestamp,
      errorCode: entity.errorCode,
      errorMessage: entity.errorMessage,
    );
  }

  static TransactionType _parseType(String? type) {
    switch (type) {
      case 'credit':
        return TransactionType.credit;
      case 'debit':
        return TransactionType.debit;
      default:
        return TransactionType.debit;
    }
  }

  static TransactionStatus _parseStatus(String? status) {
    switch (status) {
      case 'success':
        return TransactionStatus.success;
      case 'failed':
        return TransactionStatus.failed;
      case 'pending':
        return TransactionStatus.pending;
      default:
        return TransactionStatus.pending;
    }
  }
}
