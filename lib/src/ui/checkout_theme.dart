import 'package:flutter/material.dart';

/// Visual customization for the checkout WebView screen.
class CheckoutTheme {
  /// Background color for the app bar. Default: ZevPay teal.
  final Color? appBarColor;

  /// Color for the app bar title and icons. Default: white.
  final Color? appBarForegroundColor;

  /// Custom title text for the app bar. Default: "ZevPay Checkout".
  final String? appBarTitle;

  /// Whether to show the app bar. Default: true.
  final bool showAppBar;

  /// Custom loading widget shown while the checkout page loads.
  final Widget? loadingWidget;

  /// Whether to show a progress indicator in the app bar. Default: true.
  final bool showLoadingIndicator;

  const CheckoutTheme({
    this.appBarColor,
    this.appBarForegroundColor,
    this.appBarTitle,
    this.showAppBar = true,
    this.loadingWidget,
    this.showLoadingIndicator = true,
  });

  static const Color zevPayTeal = Color(0xFF0D9488);
}
