/// Response from POST /v1/checkout/session/initialize.
class SessionResponse {
  final String sessionId;
  final String reference;
  final String? merchantReference;
  final String checkoutUrl;
  final int amount;
  final String currency;
  final String expiresAt;
  final String? merchantName;
  final List<String> enabledPaymentMethods;

  const SessionResponse({
    required this.sessionId,
    required this.reference,
    this.merchantReference,
    required this.checkoutUrl,
    required this.amount,
    required this.currency,
    required this.expiresAt,
    this.merchantName,
    required this.enabledPaymentMethods,
  });

  factory SessionResponse.fromJson(Map<String, dynamic> json) {
    return SessionResponse(
      sessionId: json['session_id'] as String,
      reference: json['reference'] as String,
      merchantReference: json['merchant_reference'] as String?,
      checkoutUrl: json['checkout_url'] as String,
      amount: json['amount'] as int,
      currency: json['currency'] as String,
      expiresAt: json['expires_at'] as String,
      merchantName: json['merchant_name'] as String?,
      enabledPaymentMethods:
          (json['enabled_payment_methods'] as List<dynamic>?)
                  ?.map((e) => e as String)
                  .toList() ??
              [],
    );
  }
}
