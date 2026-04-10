import 'package:flutter_test/flutter_test.dart';
import 'package:upi_pay_app/core/utils/validators.dart';

void main() {
  group('Validators', () {
    group('Phone Number', () {
      test('valid 10-digit phone number', () {
        expect(Validators.isValidPhone('9876543210'), true);
        expect(Validators.isValidPhone('7012345678'), true);
      });

      test('invalid phone numbers', () {
        expect(Validators.isValidPhone('123456789'), false); // 9 digits
        expect(Validators.isValidPhone('12345678901'), false); // 11 digits
        expect(Validators.isValidPhone('0987654321'), false); // starts with 0
        expect(Validators.isValidPhone(''), false);
        expect(Validators.isValidPhone('abcdefghij'), false);
      });

      test('phone starting with 6-9 is valid', () {
        expect(Validators.isValidPhone('6000000000'), true);
        expect(Validators.isValidPhone('7000000000'), true);
        expect(Validators.isValidPhone('8000000000'), true);
        expect(Validators.isValidPhone('9000000000'), true);
      });

      test('phone starting with 1-5 is invalid', () {
        expect(Validators.isValidPhone('5000000000'), false);
        expect(Validators.isValidPhone('1234567890'), false);
      });

      test('validatePhone returns error message for invalid', () {
        expect(Validators.validatePhone(''), isNotNull);
        expect(Validators.validatePhone('123'), isNotNull);
        expect(Validators.validatePhone('9876543210'), isNull);
      });
    });

    group('UPI VPA', () {
      test('valid VPA formats', () {
        expect(Validators.isValidVpa('name@okaxis'), true);
        expect(Validators.isValidVpa('user123@ybl'), true);
        expect(Validators.isValidVpa('test@paytm'), true);
        expect(Validators.isValidVpa('john.doe@oksbi'), true);
      });

      test('invalid VPA formats', () {
        expect(Validators.isValidVpa(''), false);
        expect(Validators.isValidVpa('nohandle'), false);
        expect(Validators.isValidVpa('@ybl'), false);
        expect(Validators.isValidVpa('ab@x'), false); // username < 3 chars
      });

      test('extractHandle works correctly', () {
        expect(Validators.extractHandle('arjun@okaxis'), '@okaxis');
        expect(Validators.extractHandle('nohandle'), isNull);
      });

      test('validateVpa returns error for invalid', () {
        expect(Validators.validateVpa(''), isNotNull);
        expect(Validators.validateVpa('bad'), isNotNull);
        expect(Validators.validateVpa('name@okaxis'), isNull);
      });
    });

    group('Amount', () {
      test('valid amounts within RBI limits', () {
        expect(Validators.isValidAmount(1), true);
        expect(Validators.isValidAmount(100), true);
        expect(Validators.isValidAmount(100000), true);
        expect(Validators.isValidAmount(500.50), true);
      });

      test('invalid amounts', () {
        expect(Validators.isValidAmount(0), false);
        expect(Validators.isValidAmount(-1), false);
        expect(Validators.isValidAmount(100001), false);
        expect(Validators.isValidAmount(0.5), false);
      });

      test('validateAmountString returns errors correctly', () {
        expect(Validators.validateAmountString(''), isNotNull);
        expect(Validators.validateAmountString('abc'), isNotNull);
        expect(Validators.validateAmountString('0'), isNotNull);
        expect(Validators.validateAmountString('100001'), isNotNull);
        expect(Validators.validateAmountString('500'), isNull);
      });
    });

    group('OTP', () {
      test('valid 6-digit OTP', () {
        expect(Validators.isValidOtp('123456'), true);
        expect(Validators.isValidOtp('000000'), true);
        expect(Validators.isValidOtp('999999'), true);
      });

      test('invalid OTP', () {
        expect(Validators.isValidOtp('12345'), false);
        expect(Validators.isValidOtp('1234567'), false);
        expect(Validators.isValidOtp(''), false);
        expect(Validators.isValidOtp('abcdef'), false);
      });
    });

    group('UPI PIN', () {
      test('valid 6-digit PIN', () {
        expect(Validators.isValidUpiPin('123456'), true);
        expect(Validators.isValidUpiPin('000000'), true);
      });

      test('invalid PIN', () {
        expect(Validators.isValidUpiPin('12345'), false);
        expect(Validators.isValidUpiPin(''), false);
        expect(Validators.isValidUpiPin('1234567'), false);
      });
    });

    group('Note', () {
      test('valid notes (under 50 chars)', () {
        expect(Validators.isValidNote('Dinner split'), true);
        expect(Validators.isValidNote(''), true);
      });

      test('invalid note (over 50 chars)', () {
        final longNote = 'A' * 51;
        expect(Validators.isValidNote(longNote), false);
      });
    });

    group('Daily Limits', () {
      test('daily limit not exceeded', () {
        expect(Validators.isDailyLimitExceeded(50000, 10000), false);
      });

      test('daily limit exceeded', () {
        expect(Validators.isDailyLimitExceeded(95000, 10000), true);
      });

      test('daily limit warning at 80%', () {
        expect(Validators.isDailyLimitWarning(80000), true);
        expect(Validators.isDailyLimitWarning(50000), false);
      });
    });
  });
}
