/// Internal constants for the ZevPay Checkout SDK.
class ZevPayConstants {
  ZevPayConstants._();

  static const String sdkVersion = '1.0.0';
  static const String defaultApiBaseUrl = 'https://api.zevpaycheckout.com';

  /// Sentinel URL used as callback_url when initializing sessions.
  /// The WebView intercepts navigation to this URL instead of loading it.
  static const String mobileCallbackUrl =
      'https://mobile-sdk-callback.zevpaycheckout.com/result';

  static const Duration defaultTimeout = Duration(seconds: 30);
}
