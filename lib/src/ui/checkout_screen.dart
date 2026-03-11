import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/checkout_error.dart';
import '../models/checkout_result.dart';
import '../models/checkout_status.dart';
import '../utils/constants.dart';
import 'checkout_theme.dart';

/// Internal WebView screen that displays the ZevPay checkout page.
class CheckoutScreen extends StatefulWidget {
  final String checkoutUrl;
  final String sessionId;
  final CheckoutTheme theme;

  const CheckoutScreen({
    super.key,
    required this.checkoutUrl,
    required this.sessionId,
    required this.theme,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasReturned = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: _onNavigationRequest,
        onPageStarted: (_) {
          if (mounted) setState(() => _isLoading = true);
        },
        onPageFinished: (_) {
          if (mounted) setState(() => _isLoading = false);
        },
        onWebResourceError: _onWebResourceError,
      ))
      ..loadRequest(Uri.parse(widget.checkoutUrl));
  }

  NavigationDecision _onNavigationRequest(NavigationRequest request) {
    if (request.url.startsWith(ZevPayConstants.mobileCallbackUrl)) {
      final uri = Uri.tryParse(request.url);
      if (uri != null) _handleCallback(uri);
      return NavigationDecision.prevent;
    }
    return NavigationDecision.navigate;
  }

  void _handleCallback(Uri uri) {
    if (_hasReturned) return;
    _hasReturned = true;

    final status = uri.queryParameters['status'];
    final reference = uri.queryParameters['reference'];

    late CheckoutResult result;

    switch (status) {
      case 'success':
        result = CheckoutResult(
          status: CheckoutStatus.success,
          sessionId: widget.sessionId,
          reference: reference,
        );
        break;
      case 'cancelled':
        result = CheckoutResult(
          status: CheckoutStatus.cancelled,
          sessionId: widget.sessionId,
        );
        break;
      case 'expired':
        result = CheckoutResult(
          status: CheckoutStatus.expired,
          sessionId: widget.sessionId,
        );
        break;
      default:
        result = CheckoutResult(
          status: CheckoutStatus.error,
          sessionId: widget.sessionId,
          error:
              CheckoutError.unknown('Unexpected callback status: $status'),
        );
    }

    Navigator.of(context).pop(result);
  }

  void _onWebResourceError(WebResourceError error) {
    debugPrint(
        'ZevPayCheckout: WebView error ${error.errorCode}: ${error.description}');
  }

  Future<void> _handleClose() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return;
    }

    if (!_hasReturned) {
      _hasReturned = true;
      if (mounted) {
        Navigator.of(context).pop(CheckoutResult(
          status: CheckoutStatus.cancelled,
          sessionId: widget.sessionId,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final appBarColor = theme.appBarColor ?? CheckoutTheme.zevPayTeal;
    final foregroundColor = theme.appBarForegroundColor ?? Colors.white;

    // ignore: deprecated_member_use
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await _handleClose();
      },
      child: Scaffold(
        appBar: theme.showAppBar
            ? AppBar(
                title: Text(theme.appBarTitle ?? 'ZevPay Checkout'),
                backgroundColor: appBarColor,
                foregroundColor: foregroundColor,
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _handleClose,
                ),
                bottom: theme.showLoadingIndicator && _isLoading
                    ? PreferredSize(
                        preferredSize: const Size.fromHeight(2),
                        child: LinearProgressIndicator(
                          // ignore: deprecated_member_use
                          color: foregroundColor.withOpacity(0.8),
                          backgroundColor: appBarColor,
                        ),
                      )
                    : null,
              )
            : null,
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              Center(
                child: theme.loadingWidget ??
                    CircularProgressIndicator(color: appBarColor),
              ),
          ],
        ),
      ),
    );
  }
}
