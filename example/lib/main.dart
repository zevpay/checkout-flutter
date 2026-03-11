import 'package:flutter/material.dart';
import 'package:zevpay_checkout/zevpay_checkout.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZevPay Checkout Example',
      theme: ThemeData(
        colorSchemeSeed: CheckoutTheme.zevPayTeal,
        useMaterial3: true,
      ),
      home: const CheckoutExamplePage(),
    );
  }
}

class CheckoutExamplePage extends StatefulWidget {
  const CheckoutExamplePage({super.key});

  @override
  State<CheckoutExamplePage> createState() => _CheckoutExamplePageState();
}

class _CheckoutExamplePageState extends State<CheckoutExamplePage> {
  String _status = '';

  Future<void> _checkout() async {
    try {
      final result = await ZevPayCheckout.open(
        context: context,
        options: CheckoutOptions(
          apiKey: 'pk_test_your_public_key',
          email: 'customer@example.com',
          amount: 500000, // NGN 5,000 in kobo
          firstName: 'John',
          lastName: 'Doe',
          reference: 'order_${DateTime.now().millisecondsSinceEpoch}',
          metadata: {'orderId': '12345'},
          theme: const CheckoutTheme(
            appBarTitle: 'Complete Payment',
          ),
        ),
      );

      if (!mounted) return;

      switch (result.status) {
        case CheckoutStatus.success:
          setState(() => _status = 'Payment successful! Ref: ${result.reference}');
          break;
        case CheckoutStatus.cancelled:
          setState(() => _status = 'Payment cancelled');
          break;
        case CheckoutStatus.expired:
          setState(() => _status = 'Session expired');
          break;
        case CheckoutStatus.error:
          setState(() => _status = 'Error: ${result.error?.message}');
          break;
      }
    } on CheckoutError catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Checkout error: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ZevPay Checkout Example')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _checkout,
              child: const Text('Pay NGN 5,000'),
            ),
            if (_status.isNotEmpty) ...[
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  _status,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
