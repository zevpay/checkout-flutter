/// Response from GET /v1/checkout/session/{sessionId}/verify.
class VerifyResponse {
  final String sessionId;
  final String reference;
  final String? merchantReference;
  final String status;
  final int amount;
  final String currency;
  final String customerEmail;
  final String? paymentMethod;
  final String? paidAt;

  const VerifyResponse({
    required this.sessionId,
    required this.reference,
    this.merchantReference,
    required this.status,
    required this.amount,
    required this.currency,
    required this.customerEmail,
    this.paymentMethod,
    this.paidAt,
  });

  /// Whether the payment was completed and verified.
  bool get isCompleted => status == 'completed';

  /// Whether the session has expired.
  bool get isExpired => status == 'expired';

  factory VerifyResponse.fromJson(Map<String, dynamic> json) {
    return VerifyResponse(
      sessionId: json['session_id'] as String,
      reference: json['reference'] as String,
      merchantReference: json['merchant_reference'] as String?,
      status: json['status'] as String,
      amount: json['amount'] as int,
      currency: json['currency'] as String,
      customerEmail: json['customer_email'] as String,
      paymentMethod: json['payment_method'] as String?,
      paidAt: json['paid_at'] as String?,
    );
  }
}
