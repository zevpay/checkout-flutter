/// Exception thrown by ZevPay Checkout operations.
class CheckoutError implements Exception {
  /// Machine-readable error code.
  final String code;

  /// Human-readable error message.
  final String message;

  /// Optional HTTP status code (for API errors).
  final int? statusCode;

  const CheckoutError({
    required this.code,
    required this.message,
    this.statusCode,
  });

  factory CheckoutError.missingApiKey() => const CheckoutError(
        code: 'MISSING_API_KEY',
        message:
            'Public API key is required. Provide apiKey in CheckoutOptions.',
      );

  factory CheckoutError.invalidApiKey() => const CheckoutError(
        code: 'INVALID_API_KEY',
        message:
            'Use a public key (pk_live_* or pk_test_*) for client-side checkout. '
            'Secret keys must not be used in mobile apps.',
      );

  factory CheckoutError.missingEmail() => const CheckoutError(
        code: 'MISSING_EMAIL',
        message: 'Customer email address is required.',
      );

  factory CheckoutError.invalidAmount() => const CheckoutError(
        code: 'INVALID_AMOUNT',
        message:
            'Amount must be at least 10000 kobo (NGN 100). Amounts are in kobo.',
      );

  factory CheckoutError.initializationFailed(String message,
          {int? statusCode}) =>
      CheckoutError(
        code: 'INITIALIZATION_FAILED',
        message: message,
        statusCode: statusCode,
      );

  factory CheckoutError.verificationFailed(String message,
          {int? statusCode}) =>
      CheckoutError(
        code: 'VERIFICATION_FAILED',
        message: message,
        statusCode: statusCode,
      );

  factory CheckoutError.networkError(String message) => CheckoutError(
        code: 'NETWORK_ERROR',
        message: message,
      );

  factory CheckoutError.unknown(String message) => CheckoutError(
        code: 'UNKNOWN_ERROR',
        message: message,
      );

  @override
  String toString() => 'CheckoutError($code): $message';
}
