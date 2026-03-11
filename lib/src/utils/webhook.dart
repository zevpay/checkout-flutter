import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Utilities for verifying ZevPay webhook signatures.
///
/// Use on your Dart backend (dart_frog, shelf, etc.) to verify
/// that incoming webhooks are genuinely from ZevPay.
class ZevPayWebhook {
  ZevPayWebhook._();

  /// Verify a webhook signature.
  ///
  /// [payload] is the raw request body string.
  /// [signature] is the value of the `x-zevpay-signature` header.
  /// [webhookSecret] is your webhook secret from the ZevPay Dashboard.
  ///
  /// Returns `true` if the signature is valid.
  static bool verifySignature({
    required String payload,
    required String signature,
    required String webhookSecret,
  }) {
    final hmacSha256 = Hmac(sha256, utf8.encode(webhookSecret));
    final digest = hmacSha256.convert(utf8.encode(payload));
    final expectedSignature = digest.toString();

    return _constantTimeEquals(signature, expectedSignature);
  }

  /// Constant-time string comparison to prevent timing attacks.
  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }
}
