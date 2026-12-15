import 'package:flutter/material.dart';
import 'package:flutter_paystack_modal/flutter_paystack_modal.dart';

/// Run this example with a test transaction from your own backend.
///
/// 1. On your server, call `POST https://api.paystack.co/transaction/initialize`
///    with your secret test key, and set `callback_url` to [callbackUrl].
/// 2. Paste the `authorization_url` and `reference` it returns below.
/// 3. Run the app and tap "Pay".
///
/// Never put your secret key in a mobile app.
const publicKey = 'pk_test_xxxxxxxxxxxxxxxxxxxxxxxx';
const authorizationUrl = 'https://checkout.paystack.com/your_access_code';
const reference = 'your_reference';
const callbackUrl = 'https://example.com/payment/callback';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_paystack_modal example',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0BA4DB)),
      home: const CheckoutPage(),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _status = 'Not started';

  Future<void> _pay() async {
    const config = PaystackConfig.withAuthUrl(
      publicKey: publicKey,
      authorizationUrl: authorizationUrl,
      email: 'customer@example.com',
      amountInSubunit: 150000, // NGN 1,500
      reference: reference,
      callbackUrl: callbackUrl,
    );

    await showPaystackPayment(
      context: context,
      config: config,
      title: 'Pro plan',
      description: 'Monthly subscription',
      onVerify: (ref) async {
        // Call your backend here to verify `ref` with Paystack.
        // Throw if verification fails.
        await Future<void>.delayed(const Duration(seconds: 1));
      },
      onSuccess: (ref) => setState(() => _status = 'Paid: $ref'),
      onClosed: () => setState(() => _status = 'Cancelled'),
      onError: (error) => setState(() => _status = 'Error: $error'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('flutter_paystack_modal')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_status),
            const SizedBox(height: 16),
            FilledButton(onPressed: _pay, child: const Text('Pay ₦1,500')),
          ],
        ),
      ),
    );
  }
}
