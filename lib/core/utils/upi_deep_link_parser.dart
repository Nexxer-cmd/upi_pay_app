/// Parses UPI deep links from QR codes.
/// Format: upi://pay?pa=name@handle&pn=Name&am=100&cu=INR&tn=Note
class UpiDeepLinkParser {
  UpiDeepLinkParser._();

  /// Parse a UPI URI string into its components.
  /// Returns null if the URI is not a valid UPI payment link.
  static UpiPaymentData? parse(String uri) {
    try {
      if (!uri.startsWith('upi://pay')) return null;

      final uriObj = Uri.parse(uri);
      final params = uriObj.queryParameters;

      final pa = params['pa'];
      if (pa == null || pa.isEmpty) return null;

      return UpiPaymentData(
        vpa: pa,
        name: params['pn'] ?? '',
        amount: double.tryParse(params['am'] ?? ''),
        currency: params['cu'] ?? 'INR',
        note: params['tn'] ?? params['mc'] ?? '',
        merchantCode: params['mc'],
        transactionRef: params['tr'],
        url: params['url'],
      );
    } catch (_) {
      return null;
    }
  }

  /// Generate a UPI URI from payment data.
  static String generate({
    required String vpa,
    required String name,
    double? amount,
    String currency = 'INR',
    String? note,
  }) {
    final params = <String, String>{
      'pa': vpa,
      'pn': name,
      'cu': currency,
    };

    if (amount != null) {
      params['am'] = amount.toStringAsFixed(2);
    }
    if (note != null && note.isNotEmpty) {
      params['tn'] = note;
    }

    final uri = Uri(
      scheme: 'upi',
      host: 'pay',
      queryParameters: params,
    );

    return uri.toString();
  }

  /// Quick check if a string looks like a UPI QR code.
  static bool isUpiQr(String data) {
    return data.startsWith('upi://pay');
  }
}

/// Parsed UPI payment data from a QR code or deep link.
class UpiPaymentData {
  final String vpa;
  final String name;
  final double? amount;
  final String currency;
  final String note;
  final String? merchantCode;
  final String? transactionRef;
  final String? url;

  const UpiPaymentData({
    required this.vpa,
    required this.name,
    this.amount,
    this.currency = 'INR',
    this.note = '',
    this.merchantCode,
    this.transactionRef,
    this.url,
  });

  /// Whether this has a pre-filled amount
  bool get hasAmount => amount != null && amount! > 0;
}
