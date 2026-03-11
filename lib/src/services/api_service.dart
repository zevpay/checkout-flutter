import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/checkout_error.dart';
import '../models/session_response.dart';
import '../models/verify_response.dart';
import '../utils/constants.dart';

/// Internal HTTP client for the ZevPay Checkout REST API.
class ApiService {
  final String _apiKey;
  final String _baseUrl;
  final http.Client _httpClient;

  ApiService({
    required String apiKey,
    String? baseUrl,
    http.Client? httpClient,
  })  : _apiKey = apiKey,
        _baseUrl = baseUrl ?? ZevPayConstants.defaultApiBaseUrl,
        _httpClient = httpClient ?? http.Client();

  /// Initialize a checkout session.
  Future<SessionResponse> initializeSession({
    required int amount,
    required String email,
    String currency = 'NGN',
    String? customerName,
    String? reference,
    Map<String, dynamic>? metadata,
    List<String>? paymentMethods,
    String? callbackUrl,
  }) async {
    final body = <String, dynamic>{
      'amount': amount,
      'email': email,
      'currency': currency,
      if (customerName != null) 'customer_name': customerName,
      if (reference != null) 'reference': reference,
      if (metadata != null) 'metadata': metadata,
      if (paymentMethods != null) 'payment_methods': paymentMethods,
      if (callbackUrl != null) 'callback_url': callbackUrl,
    };

    final data = await _request('POST', '/v1/checkout/session/initialize',
        body: body);
    return SessionResponse.fromJson(data);
  }

  /// Verify a checkout session.
  Future<VerifyResponse> verifySession(String sessionId) async {
    final data =
        await _request('GET', '/v1/checkout/session/$sessionId/verify');
    return VerifyResponse.fromJson(data);
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final headers = {
      'Content-Type': 'application/json',
      'x-api-key': _apiKey,
      'x-sdk-platform': 'flutter',
      'x-sdk-version': ZevPayConstants.sdkVersion,
    };

    late http.Response response;
    try {
      if (method == 'POST') {
        response = await _httpClient
            .post(uri, headers: headers, body: jsonEncode(body))
            .timeout(ZevPayConstants.defaultTimeout);
      } else {
        response = await _httpClient
            .get(uri, headers: headers)
            .timeout(ZevPayConstants.defaultTimeout);
      }
    } on TimeoutException {
      throw CheckoutError.networkError('Request timed out');
    } on Exception catch (e) {
      throw CheckoutError.networkError(e.toString());
    }

    final Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw CheckoutError(
        code: 'INVALID_RESPONSE',
        message: 'Invalid response from server',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = json['message'] as String? ??
          'Request failed with status ${response.statusCode}';
      throw CheckoutError(
        code: 'API_ERROR',
        message: message,
        statusCode: response.statusCode,
      );
    }

    return json['data'] as Map<String, dynamic>;
  }

  void dispose() {
    _httpClient.close();
  }
}
