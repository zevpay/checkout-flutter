/// ZevPay Checkout SDK for Flutter.
///
/// Accept payments in your Flutter app using ZevPay Checkout.
/// Opens a WebView with the ZevPay standard checkout page,
/// then returns the result to your app.
///
/// ```dart
/// import 'package:zevpay_checkout/zevpay_checkout.dart';
///
/// final result = await ZevPayCheckout.open(
///   context: context,
///   options: CheckoutOptions(
///     apiKey: 'pk_test_your_key',
///     email: 'customer@example.com',
///     amount: 500000,
///   ),
/// );
///
/// if (result.isSuccess) {
///   await verifyPaymentOnServer(result.reference!);
/// }
/// ```
library zevpay_checkout;

export 'src/zevpay_checkout.dart';

export 'src/models/checkout_error.dart';
export 'src/models/checkout_options.dart';
export 'src/models/checkout_result.dart';
export 'src/models/checkout_status.dart';
export 'src/models/session_response.dart';
export 'src/models/verify_response.dart';

export 'src/ui/checkout_theme.dart';

export 'src/utils/webhook.dart';
