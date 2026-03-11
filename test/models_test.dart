import 'package:flutter_test/flutter_test.dart';
import 'package:zevpay_checkout/zevpay_checkout.dart';

void main() {
  group('CheckoutOptions', () {
    test('valid options pass validation', () {
      const options = CheckoutOptions(
        apiKey: 'pk_test_abc123',
        email: 'test@example.com',
        amount: 500000,
      );
      expect(() => options.validate(), returnsNormally);
    });

    test('empty apiKey throws MISSING_API_KEY', () {
      const options = CheckoutOptions(
        apiKey: '',
        email: 'test@example.com',
        amount: 500000,
      );
      expect(
        () => options.validate(),
        throwsA(isA<CheckoutError>()
            .having((e) => e.code, 'code', 'MISSING_API_KEY')),
      );
    });

    test('secret key throws INVALID_API_KEY', () {
      const options = CheckoutOptions(
        apiKey: 'sk_test_abc123',
        email: 'test@example.com',
        amount: 500000,
      );
      expect(
        () => options.validate(),
        throwsA(isA<CheckoutError>()
            .having((e) => e.code, 'code', 'INVALID_API_KEY')),
      );
    });

    test('random key throws INVALID_API_KEY', () {
      const options = CheckoutOptions(
        apiKey: 'random_key',
        email: 'test@example.com',
        amount: 500000,
      );
      expect(
        () => options.validate(),
        throwsA(isA<CheckoutError>()
            .having((e) => e.code, 'code', 'INVALID_API_KEY')),
      );
    });

    test('empty email throws MISSING_EMAIL', () {
      const options = CheckoutOptions(
        apiKey: 'pk_test_abc123',
        email: '',
        amount: 500000,
      );
      expect(
        () => options.validate(),
        throwsA(isA<CheckoutError>()
            .having((e) => e.code, 'code', 'MISSING_EMAIL')),
      );
    });

    test('amount below 10000 throws INVALID_AMOUNT', () {
      const options = CheckoutOptions(
        apiKey: 'pk_test_abc123',
        email: 'test@example.com',
        amount: 5000,
      );
      expect(
        () => options.validate(),
        throwsA(isA<CheckoutError>()
            .having((e) => e.code, 'code', 'INVALID_AMOUNT')),
      );
    });

    test('currency defaults to NGN', () {
      const options = CheckoutOptions(
        apiKey: 'pk_test_abc123',
        email: 'test@example.com',
        amount: 500000,
      );
      expect(options.currency, 'NGN');
    });
  });

  group('CheckoutResult', () {
    test('isSuccess returns true for success status', () {
      const result = CheckoutResult(
        status: CheckoutStatus.success,
        sessionId: 'ses_123',
        reference: 'REF-123',
      );
      expect(result.isSuccess, isTrue);
      expect(result.isCancelled, isFalse);
    });

    test('isCancelled returns true for cancelled status', () {
      const result = CheckoutResult(
        status: CheckoutStatus.cancelled,
        sessionId: 'ses_123',
      );
      expect(result.isCancelled, isTrue);
      expect(result.isSuccess, isFalse);
    });

    test('reference is null for non-success', () {
      const result = CheckoutResult(
        status: CheckoutStatus.expired,
        sessionId: 'ses_123',
      );
      expect(result.reference, isNull);
    });
  });

  group('CheckoutError', () {
    test('toString includes code and message', () {
      const error = CheckoutError(
        code: 'TEST_ERROR',
        message: 'test message',
      );
      expect(error.toString(), 'CheckoutError(TEST_ERROR): test message');
    });

    test('named constructors produce correct codes', () {
      expect(CheckoutError.missingApiKey().code, 'MISSING_API_KEY');
      expect(CheckoutError.invalidApiKey().code, 'INVALID_API_KEY');
      expect(CheckoutError.missingEmail().code, 'MISSING_EMAIL');
      expect(CheckoutError.invalidAmount().code, 'INVALID_AMOUNT');
      expect(CheckoutError.networkError('msg').code, 'NETWORK_ERROR');
      expect(CheckoutError.unknown('msg').code, 'UNKNOWN_ERROR');
    });

    test('initializationFailed includes statusCode', () {
      final error = CheckoutError.initializationFailed('fail', statusCode: 400);
      expect(error.code, 'INITIALIZATION_FAILED');
      expect(error.statusCode, 400);
    });
  });

  group('SessionResponse', () {
    test('fromJson parses correctly', () {
      final json = {
        'session_id': 'ses_abc',
        'reference': 'ZVP-CKO-S-123',
        'merchant_reference': 'ORDER-123',
        'checkout_url': 'https://secure.zevpaycheckout.com/ses_abc',
        'amount': 500000,
        'currency': 'NGN',
        'expires_at': '2026-03-11T02:30:00Z',
        'merchant_name': 'Test Store',
        'enabled_payment_methods': ['bank_transfer', 'payid'],
      };

      final response = SessionResponse.fromJson(json);
      expect(response.sessionId, 'ses_abc');
      expect(response.reference, 'ZVP-CKO-S-123');
      expect(response.merchantReference, 'ORDER-123');
      expect(response.checkoutUrl,
          'https://secure.zevpaycheckout.com/ses_abc');
      expect(response.amount, 500000);
      expect(response.currency, 'NGN');
      expect(response.merchantName, 'Test Store');
      expect(response.enabledPaymentMethods, ['bank_transfer', 'payid']);
    });

    test('fromJson handles missing optional fields', () {
      final json = {
        'session_id': 'ses_abc',
        'reference': 'ZVP-CKO-S-123',
        'checkout_url': 'https://secure.zevpaycheckout.com/ses_abc',
        'amount': 500000,
        'currency': 'NGN',
        'expires_at': '2026-03-11T02:30:00Z',
      };

      final response = SessionResponse.fromJson(json);
      expect(response.merchantReference, isNull);
      expect(response.merchantName, isNull);
      expect(response.enabledPaymentMethods, isEmpty);
    });
  });

  group('VerifyResponse', () {
    test('fromJson parses correctly', () {
      final json = {
        'session_id': 'ses_abc',
        'reference': 'ZVP-CKO-S-123',
        'status': 'completed',
        'amount': 500000,
        'currency': 'NGN',
        'customer_email': 'test@example.com',
        'payment_method': 'bank_transfer',
        'paid_at': '2026-03-11T02:00:00Z',
      };

      final response = VerifyResponse.fromJson(json);
      expect(response.sessionId, 'ses_abc');
      expect(response.status, 'completed');
      expect(response.isCompleted, isTrue);
      expect(response.isExpired, isFalse);
      expect(response.paymentMethod, 'bank_transfer');
      expect(response.paidAt, '2026-03-11T02:00:00Z');
    });

    test('isExpired returns true for expired status', () {
      final json = {
        'session_id': 'ses_abc',
        'reference': 'ZVP-CKO-S-123',
        'status': 'expired',
        'amount': 500000,
        'currency': 'NGN',
        'customer_email': 'test@example.com',
      };

      final response = VerifyResponse.fromJson(json);
      expect(response.isExpired, isTrue);
      expect(response.isCompleted, isFalse);
    });
  });
}
