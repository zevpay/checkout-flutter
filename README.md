# ZevPay Checkout for Flutter

Official Flutter SDK for [ZevPay Checkout](https://docs.zevpaycheckout.com). Accept payments via bank transfer and PayID in your Flutter app.

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  zevpay_checkout: ^1.0.0
```

Then run:

```bash
flutter pub get
```

## Quick Start

```dart
import 'package:zevpay_checkout/zevpay_checkout.dart';

final result = await ZevPayCheckout.open(
  context: context,
  options: CheckoutOptions(
    apiKey: 'pk_test_your_public_key',
    email: 'customer@example.com',
    amount: 500000, // NGN 5,000 in kobo
  ),
);

if (result.isSuccess) {
  print('Payment successful! Ref: ${result.reference}');
  // Verify on your server, then fulfill the order
}
```

## How It Works

1. `ZevPayCheckout.open()` initializes a checkout session via the ZevPay API
2. Opens the standard checkout page in a WebView
3. The customer selects a payment method and completes payment
4. The SDK intercepts the callback and returns a `CheckoutResult`

## Usage

### Open Checkout

```dart
try {
  final result = await ZevPayCheckout.open(
    context: context,
    options: CheckoutOptions(
      apiKey: 'pk_test_your_public_key',
      email: 'customer@example.com',
      amount: 500000, // NGN 5,000 in kobo
      currency: 'NGN',
      reference: 'ORDER-123',
      firstName: 'John',
      lastName: 'Doe',
      metadata: {'order_id': '123'},
      paymentMethods: ['bank_transfer', 'payid'],
      theme: CheckoutTheme(
        appBarColor: Colors.teal,
        appBarTitle: 'Pay Now',
      ),
    ),
  );

  switch (result.status) {
    case CheckoutStatus.success:
      print('Paid! Reference: ${result.reference}');
      break;
    case CheckoutStatus.cancelled:
      print('User cancelled');
      break;
    case CheckoutStatus.expired:
      print('Session expired');
      break;
    case CheckoutStatus.error:
      print('Error: ${result.error?.message}');
      break;
  }
} on CheckoutError catch (e) {
  print('Initialization failed: ${e.message}');
}
```

### Verify Payment (Server-side Dart only)

```dart
// Only use on your Dart backend — never in client-side Flutter code
final verified = await ZevPayCheckout.verify(
  secretKey: 'sk_test_your_secret_key',
  sessionId: result.sessionId,
);

if (verified.isCompleted) {
  print('Payment confirmed at: ${verified.paidAt}');
}
```

### Webhook Verification (Server-side Dart)

```dart
import 'package:zevpay_checkout/zevpay_checkout.dart';

final isValid = ZevPayWebhook.verifySignature(
  payload: requestBody,
  signature: request.headers['x-zevpay-signature']!,
  webhookSecret: Platform.environment['ZEVPAY_WEBHOOK_SECRET']!,
);
```

### Customize the Checkout Screen

```dart
CheckoutTheme(
  appBarColor: Colors.indigo,
  appBarForegroundColor: Colors.white,
  appBarTitle: 'Complete Payment',
  showAppBar: true,
  showLoadingIndicator: true,
  loadingWidget: const CircularProgressIndicator(), // Custom loading widget
)
```

## CheckoutOptions

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `apiKey` | `String` | Yes | — | Public API key (`pk_live_*` or `pk_test_*`) |
| `email` | `String` | Yes | — | Customer's email address |
| `amount` | `int` | Yes | — | Amount in kobo (min: 10000 = NGN 100) |
| `currency` | `String` | No | `'NGN'` | Currency code |
| `reference` | `String?` | No | Auto | Your transaction reference |
| `firstName` | `String?` | No | — | Customer's first name |
| `lastName` | `String?` | No | — | Customer's last name |
| `metadata` | `Map?` | No | — | Custom metadata |
| `paymentMethods` | `List<String>?` | No | All | `['bank_transfer', 'payid']` |
| `theme` | `CheckoutTheme?` | No | Default | Visual customization |

## CheckoutResult

| Property | Type | Description |
|----------|------|-------------|
| `status` | `CheckoutStatus` | `success`, `cancelled`, `expired`, or `error` |
| `reference` | `String?` | Transaction reference (success only) |
| `sessionId` | `String` | Session ID |
| `error` | `CheckoutError?` | Error details (error only) |
| `isSuccess` | `bool` | Convenience getter |
| `isCancelled` | `bool` | Convenience getter |

## Error Handling

`ZevPayCheckout.open()` throws `CheckoutError` for initialization failures (invalid API key, network error, etc.). Cancellation and expiry are **not** exceptions — they are returned in the `CheckoutResult`.

```dart
try {
  final result = await ZevPayCheckout.open(...);
  // Handle result.status
} on CheckoutError catch (e) {
  // Handle initialization error
  print('${e.code}: ${e.message}');
}
```

## Platform Support

| Platform | Support |
|----------|---------|
| Android | Supported |
| iOS | Supported |
| Web | Not supported (use [@zevpay/inline](https://docs.zevpaycheckout.com/sdks/inline)) |
| macOS/Windows/Linux | Not supported |

## Amount Format

All amounts are in **kobo** (smallest currency unit):

| Naira | Kobo |
|-------|------|
| NGN 100 | `10000` |
| NGN 1,000 | `100000` |
| NGN 5,000 | `500000` |

Minimum: NGN 100 (10,000 kobo).

## Requirements

- Flutter 3.10+
- Dart 3.0+

## License

MIT
