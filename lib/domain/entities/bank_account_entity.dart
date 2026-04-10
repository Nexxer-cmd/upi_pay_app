import 'package:equatable/equatable.dart';

/// Domain entity representing a linked bank account.
class BankAccountEntity extends Equatable {
  final String id;
  final String bankName;
  final String maskedAccountNumber; // e.g., "••••1234"
  final String ifsc;
  final bool isPrimary;
  final String handle; // e.g., "@okaxis"
  final double balance;

  const BankAccountEntity({
    required this.id,
    required this.bankName,
    required this.maskedAccountNumber,
    required this.ifsc,
    this.isPrimary = false,
    required this.handle,
    this.balance = 0,
  });

  /// Full VPA from account holder name
  String vpa(String username) => '$username$handle';

  @override
  List<Object?> get props => [id, bankName, maskedAccountNumber, isPrimary, handle];
}
