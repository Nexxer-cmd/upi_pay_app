import 'package:flutter_test/flutter_test.dart';
import 'package:upi_pay_app/core/utils/formatters.dart';

void main() {
  group('Formatters', () {
    group('Indian Currency', () {
      test('formats with ₹ symbol and Indian numbering', () {
        expect(Formatters.formatCurrency(1000), '₹1,000');
        expect(Formatters.formatCurrency(100000), '₹1,00,000');
        expect(Formatters.formatCurrency(1234567), '₹12,34,567');
      });

      test('formats zero and small amounts', () {
        expect(Formatters.formatCurrency(0), '₹0');
        expect(Formatters.formatCurrency(1), '₹1');
        expect(Formatters.formatCurrency(99), '₹99');
      });

      test('formats decimal amounts', () {
        expect(Formatters.formatCurrency(500.50), contains('500'));
      });

      test('formats negative amounts (debits)', () {
        final result = Formatters.formatCurrency(-1500);
        expect(result, contains('1,500'));
      });
    });

    group('Phone Masking', () {
      test('masks phone number correctly', () {
        final result = Formatters.maskPhone('9876543210');
        expect(result, contains('••••'));
        expect(result, contains('3210'));
      });
    });

    group('Transaction ID', () {
      test('truncates long transaction IDs', () {
        final longId = 'TXN1234567890ABCDEFGHIJ';
        final result = Formatters.formatTxnId(longId);
        expect(result.length, lessThan(longId.length + 5));
        expect(result, contains('...'));
      });

      test('short IDs remain unchanged', () {
        final shortId = 'TXN123';
        final result = Formatters.formatTxnId(shortId);
        expect(result, shortId);
      });
    });

    group('Date/Time', () {
      test('formats date and time', () {
        final date = DateTime(2026, 4, 10, 14, 30);
        final result = Formatters.formatDateTime(date);
        expect(result, isNotEmpty);
        expect(result, contains('2026'));
      });

      test('formats time only', () {
        final date = DateTime(2026, 4, 10, 14, 30);
        final result = Formatters.formatTime(date);
        expect(result, isNotEmpty);
      });

      test('formats relative dates', () {
        expect(Formatters.formatRelativeDate(DateTime.now()), 'Today');
        expect(
          Formatters.formatRelativeDate(
              DateTime.now().subtract(const Duration(days: 1))),
          'Yesterday',
        );
      });
    });

    group('Timer', () {
      test('formats countdown timer', () {
        expect(Formatters.formatTimer(90), '01:30');
        expect(Formatters.formatTimer(30), '00:30');
        expect(Formatters.formatTimer(0), '00:00');
        expect(Formatters.formatTimer(120), '02:00');
      });
    });
  });
}
