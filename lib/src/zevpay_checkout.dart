import 'package:flutter/material.dart';

import 'models/checkout_error.dart';
import 'models/checkout_options.dart';
import 'models/checkout_result.dart';
import 'models/checkout_status.dart';
import 'models/session_response.dart';
import 'models/verify_response.dart';
import 'services/api_service.dart';
import 'ui/checkout_screen.dart';
import 'ui/checkout_theme.dart';
import 'utils/constants.dart';

/// ZevPay Checkout SDK for Flutter.
///
/// ```dart
/// final result = await ZevPayCheckout.open(
///   context: context,
///   options: CheckoutOptions(
///     apiKey: 'pk_test_your_key',
///     email: 'customer@example.com',
///     amount: 500000, // NGN 5,000 in kobo
///   ),
/// );
///
/// if (result.isSuccess) {
///   print('Payment successful! Ref: ${result.reference}');
/// }
/// ```
class ZevPayCheckout {
  ZevPayCheckout._();

  /// Open a checkout session in a WebView.
  ///
  /// Validates options, initializes a session via the API, opens the
  /// standard checkout page in a WebView, and returns a [CheckoutResult]
  /// when the user completes, cancels, or the session expires.
  ///
  /// Throws [CheckoutError] if initialization fails (invalid API key,
  /// network error, etc.). Does NOT throw for cancellation or expiry.
  static Future<CheckoutResult> open({
    required BuildContext context,
    required CheckoutOptions options,
    String? apiBaseUrl,
  }) async {
    options.validate();

    final api = ApiService(apiKey: options.apiKey, baseUrl: apiBaseUrl);

    final SessionResponse session;
    try {
      final nameParts = [options.firstName, options.lastName]
          .where((s) => s != null && s.isNotEmpty);
      final customerName = nameParts.isEmpty ? null : nameParts.join(' ');

      session = await api.initializeSession(
        amount: options.amount,
        email: options.email,
        currency: options.currency,
        customerName: customerName,
        reference: options.reference,
        metadata: options.metadata,
        paymentMethods: options.paymentMethods,
        callbackUrl: ZevPayConstants.mobileCallbackUrl,
      );
    } on CheckoutError {
      rethrow;
    } catch (e) {
      throw CheckoutError.initializationFailed(e.toString());
    } finally {
      api.dispose();
    }

    // Append ?pk=... so the standard checkout page can authenticate
    final checkoutUri = Uri.parse(session.checkoutUrl);
    final fullCheckoutUrl = checkoutUri.replace(
      queryParameters: {
        ...checkoutUri.queryParameters,
        'pk': options.apiKey,
      },
    ).toString();

    if (!context.mounted) {
      throw CheckoutError.unknown('Context is no longer mounted');
    }

    final result = await Navigator.of(context).push<CheckoutResult>(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          checkoutUrl: fullCheckoutUrl,
          sessionId: session.sessionId,
          theme: options.theme ?? const CheckoutTheme(),
        ),
        fullscreenDialog: true,
      ),
    );

    return result ??
        CheckoutResult(
          status: CheckoutStatus.cancelled,
          sessionId: session.sessionId,
        );
  }

  /// Verify a checkout session.
  ///
  /// Requires a SECRET key (`sk_live_*` or `sk_test_*`).
  /// Use this on your Dart backend — never call from client-side Flutter.
  static Future<VerifyResponse> verify({
    required String sessionId,
    required String secretKey,
    String? apiBaseUrl,
  }) async {
    if (!secretKey.startsWith('sk_')) {
      throw const CheckoutError(
        code: 'INVALID_KEY_TYPE',
        message:
            'verify() requires a secret key (sk_live_* or sk_test_*). '
            'Do not use public keys for verification.',
      );
    }

    final api = ApiService(apiKey: secretKey, baseUrl: apiBaseUrl);
    try {
      return await api.verifySession(sessionId);
    } finally {
      api.dispose();
    }
  }
}
