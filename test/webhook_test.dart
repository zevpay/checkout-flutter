import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zevpay_checkout/zevpay_checkout.dart';

String _sign(String payload, String secret) {
  final hmac = Hmac(sha256, utf8.encode(secret));
  return hmac.convert(utf8.encode(payload)).toString();
}

void main() {
  const secret = 'whsec_test_secret_123';

  group('ZevPayWebhook.verifySignature', () {
    test('valid signature returns true', () {
      const payload =
          '{"event":"charge.success","data":{"reference":"TXN-123"}}';
      final sig = _sign(payload, secret);

      expect(
        ZevPayWebhook.verifySignature(
          payload: payload,
          signature: sig,
          webhookSecret: secret,
        ),
        isTrue,
      );
    });

    test('invalid signature returns false', () {
      const payload =
          '{"event":"charge.success","data":{"reference":"TXN-123"}}';

      expect(
        ZevPayWebhook.verifySignature(
          payload: payload,
          signature: 'invalid_signature',
          webhookSecret: secret,
        ),
        isFalse,
      );
    });

    test('tampered payload returns false', () {
      const payload =
          '{"event":"charge.success","data":{"reference":"TXN-123"}}';
      final sig = _sign(payload, secret);

      const tampered =
          '{"event":"charge.success","data":{"reference":"TXN-FAKE"}}';

      expect(
        ZevPayWebhook.verifySignature(
          payload: tampered,
          signature: sig,
          webhookSecret: secret,
        ),
        isFalse,
      );
    });

    test('wrong secret returns false', () {
      const payload =
          '{"event":"charge.success","data":{"reference":"TXN-123"}}';
      final sig = _sign(payload, secret);

      expect(
        ZevPayWebhook.verifySignature(
          payload: payload,
          signature: sig,
          webhookSecret: 'wrong_secret',
        ),
        isFalse,
      );
    });

    test('empty payload and valid signature returns true', () {
      const payload = '';
      final sig = _sign(payload, secret);

      expect(
        ZevPayWebhook.verifySignature(
          payload: payload,
          signature: sig,
          webhookSecret: secret,
        ),
        isTrue,
      );
    });
  });
}
