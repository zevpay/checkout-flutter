/// The outcome of a checkout session.
enum CheckoutStatus {
  /// Payment completed successfully.
  success,

  /// User cancelled or closed the checkout.
  cancelled,

  /// Checkout session expired (30-minute timeout).
  expired,

  /// An error occurred during checkout.
  error,
}
