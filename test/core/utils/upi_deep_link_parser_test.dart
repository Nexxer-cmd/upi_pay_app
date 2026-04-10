import 'package:flutter_test/flutter_test.dart';
import 'package:upi_pay_app/core/utils/upi_deep_link_parser.dart';

void main() {
  group('UpiDeepLinkParser', () {
    test('parses a standard UPI QR URI', () {
      const uri = 'upi://pay?pa=rahul@oksbi&pn=Rahul%20Sharma&am=500&cu=INR';
      final data = UpiDeepLinkParser.parse(uri);

      expect(data, isNotNull);
      expect(data!.vpa, 'rahul@oksbi');
      expect(data.name, 'Rahul Sharma');
      expect(data.amount, 500.0);
      expect(data.currency, 'INR');
    });

    test('parses a URI without amount', () {
      const uri = 'upi://pay?pa=shop@ybl&pn=MyShop&cu=INR';
      final data = UpiDeepLinkParser.parse(uri);

      expect(data, isNotNull);
      expect(data!.vpa, 'shop@ybl');
      expect(data.amount, isNull);
      expect(data.hasAmount, false);
    });

    test('parses a URI with note', () {
      const uri = 'upi://pay?pa=user@paytm&pn=User&am=100&cu=INR&tn=Coffee';
      final data = UpiDeepLinkParser.parse(uri);

      expect(data, isNotNull);
      expect(data!.note, 'Coffee');
    });

    test('returns null for non-UPI URI', () {
      expect(UpiDeepLinkParser.parse('https://google.com'), isNull);
      expect(UpiDeepLinkParser.parse('random string'), isNull);
      expect(UpiDeepLinkParser.parse(''), isNull);
    });

    test('returns null for UPI URI without VPA', () {
      const uri = 'upi://pay?pn=Name&cu=INR';
      expect(UpiDeepLinkParser.parse(uri), isNull);
    });

    test('isUpiQr correctly identifies UPI QR data', () {
      expect(UpiDeepLinkParser.isUpiQr('upi://pay?pa=test@axis'), true);
      expect(UpiDeepLinkParser.isUpiQr('https://example.com'), false);
    });

    test('generates valid UPI URI', () {
      final uri = UpiDeepLinkParser.generate(
        vpa: 'arjun@okaxis',
        name: 'Arjun',
        amount: 500,
      );

      expect(uri, contains('upi'));
      // @ gets URL-encoded to %40 by Uri class
      expect(uri, contains('arjun'));
      expect(uri, contains('okaxis'));
      expect(uri, contains('500'));
    });
  });
}
