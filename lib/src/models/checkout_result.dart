import 'checkout_error.dart';
import 'checkout_status.dart';

/// The result of a checkout session opened via [ZevPayCheckout.open].
class CheckoutResult {
  /// The outcome status.
  final CheckoutStatus status;

  /// The ZevPay transaction reference (present when status is success).
  final String? reference;

  /// The session ID.
  final String sessionId;

  /// Error details (present when status is error).
  final CheckoutError? error;

  const CheckoutResult({
    required this.status,
    required this.sessionId,
    this.reference,
    this.error,
  });

  /// Whether the payment completed successfully.
  bool get isSuccess => status == CheckoutStatus.success;

  /// Whether the user cancelled.
  bool get isCancelled => status == CheckoutStatus.cancelled;
}
