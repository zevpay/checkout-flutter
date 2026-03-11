import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zevpay_checkout/zevpay_checkout.dart';

import 'package:zevpay_checkout/src/services/api_service.dart';
import 'package:zevpay_checkout/src/utils/constants.dart';

void main() {
  group('ApiService.initializeSession', () {
    test('successful initialization returns SessionResponse', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/v1/checkout/session/initialize');
        expect(request.headers['x-api-key'], 'pk_test_abc123');
        expect(request.headers['x-sdk-platform'], 'flutter');
        expect(request.headers['x-sdk-version'], ZevPayConstants.sdkVersion);

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['amount'], 500000);
        expect(body['email'], 'test@example.com');

        return http.Response(
          jsonEncode({
            'data': {
              'session_id': 'ses_abc',
              'reference': 'ZVP-CKO-S-123',
              'checkout_url': 'https://secure.zevpaycheckout.com/ses_abc',
              'amount': 500000,
              'currency': 'NGN',
              'expires_at': '2026-03-11T02:30:00Z',
              'enabled_payment_methods': ['bank_transfer'],
            },
          }),
          200,
        );
      });

      final api = ApiService(
        apiKey: 'pk_test_abc123',
        httpClient: mockClient,
      );

      final session = await api.initializeSession(
        amount: 500000,
        email: 'test@example.com',
      );

      expect(session.sessionId, 'ses_abc');
      expect(session.reference, 'ZVP-CKO-S-123');
      expect(session.amount, 500000);
    });

    test('sends optional fields when provided', () async {
      final mockClient = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['customer_name'], 'John Doe');
        expect(body['reference'], 'ORDER-123');
        expect(body['metadata'], {'order_id': '123'});
        expect(body['payment_methods'], ['bank_transfer']);
        expect(body['callback_url'], 'https://example.com/callback');

        return http.Response(
          jsonEncode({
            'data': {
              'session_id': 'ses_abc',
              'reference': 'ZVP-CKO-S-123',
              'checkout_url': 'https://secure.zevpaycheckout.com/ses_abc',
              'amount': 500000,
              'currency': 'NGN',
              'expires_at': '2026-03-11T02:30:00Z',
            },
          }),
          200,
        );
      });

      final api = ApiService(
        apiKey: 'pk_test_abc123',
        httpClient: mockClient,
      );

      await api.initializeSession(
        amount: 500000,
        email: 'test@example.com',
        customerName: 'John Doe',
        reference: 'ORDER-123',
        metadata: {'order_id': '123'},
        paymentMethods: ['bank_transfer'],
        callbackUrl: 'https://example.com/callback',
      );
    });

    test('400 error throws CheckoutError with API message', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Invalid amount'}),
          400,
        );
      });

      final api = ApiService(
        apiKey: 'pk_test_abc123',
        httpClient: mockClient,
      );

      expect(
        () => api.initializeSession(amount: 500000, email: 'test@example.com'),
        throwsA(isA<CheckoutError>()
            .having((e) => e.message, 'message', 'Invalid amount')
            .having((e) => e.statusCode, 'statusCode', 400)),
      );
    });

    test('401 error throws CheckoutError', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Invalid API key'}),
          401,
        );
      });

      final api = ApiService(
        apiKey: 'pk_test_bad',
        httpClient: mockClient,
      );

      expect(
        () => api.initializeSession(amount: 500000, email: 'test@example.com'),
        throwsA(isA<CheckoutError>()
            .having((e) => e.statusCode, 'statusCode', 401)),
      );
    });

    test('malformed JSON throws CheckoutError', () async {
      final mockClient = MockClient((request) async {
        return http.Response('not json', 200);
      });

      final api = ApiService(
        apiKey: 'pk_test_abc123',
        httpClient: mockClient,
      );

      expect(
        () => api.initializeSession(amount: 500000, email: 'test@example.com'),
        throwsA(isA<CheckoutError>()
            .having((e) => e.code, 'code', 'INVALID_RESPONSE')),
      );
    });

    test('network error throws CheckoutError', () async {
      final mockClient = MockClient((request) async {
        throw Exception('Connection refused');
      });

      final api = ApiService(
        apiKey: 'pk_test_abc123',
        httpClient: mockClient,
      );

      expect(
        () => api.initializeSession(amount: 500000, email: 'test@example.com'),
        throwsA(isA<CheckoutError>()
            .having((e) => e.code, 'code', 'NETWORK_ERROR')),
      );
    });
  });

  group('ApiService.verifySession', () {
    test('successful verification returns VerifyResponse', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/v1/checkout/session/ses_abc/verify');

        return http.Response(
          jsonEncode({
            'data': {
              'session_id': 'ses_abc',
              'reference': 'ZVP-CKO-S-123',
              'status': 'completed',
              'amount': 500000,
              'currency': 'NGN',
              'customer_email': 'test@example.com',
              'payment_method': 'bank_transfer',
              'paid_at': '2026-03-11T02:00:00Z',
            },
          }),
          200,
        );
      });

      final api = ApiService(
        apiKey: 'sk_test_abc123',
        httpClient: mockClient,
      );

      final result = await api.verifySession('ses_abc');
      expect(result.sessionId, 'ses_abc');
      expect(result.status, 'completed');
      expect(result.isCompleted, isTrue);
    });
  });
}
