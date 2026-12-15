# flutter_paystack_modal

[![pub package](https://img.shields.io/pub/v/flutter_paystack_modal.svg)](https://pub.dev/packages/flutter_paystack_modal)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Paystack checkout inside a Flutter bottom-sheet modal, built on `webview_flutter` with a fully controlled `WebViewController`. No dependency on `flutter_paystack_plus` or `paystack_payment`.

<!-- Add screenshots here once they're in the repo, e.g.
<p>
  <img src="https://raw.githubusercontent.com/Shegzzy/flutter_paystack_modal/main/doc/screenshots/checkout.png" width="260" alt="Checkout in the bottom sheet">
  <img src="https://raw.githubusercontent.com/Shegzzy/flutter_paystack_modal/main/doc/screenshots/verifying.png" width="260" alt="Verifying the payment">
</p>
-->

## Why this package?

Existing Paystack packages rely on the Paystack JS SDK's own callback mechanism to fire `onSuccess` and `onClosed`. If the WebView closes before the JS has a chance to fire those events, the callbacks never arrive — and your app never learns whether the user paid.

`flutter_paystack_modal` intercepts Paystack's redirect URLs directly at the navigation layer (`NavigationDelegate.onNavigationRequest`), **before** any page load happens. Callbacks fire reliably, every time — even if the checkout page never finishes loading.

**Other things it gets right:**

- **Verification is part of the flow.** The `onVerify` hook runs your backend verification *between* Paystack's redirect and `onSuccess`, so "success" in your app always means "verified on your server" — never just "the WebView said so."
- **Clear payment states.** The sheet tracks the whole flow as a sealed `PaymentState` (loading, ready, verifying, success, cancelled, error) and handles each one, so a payment never ends in a silent, unknown state.
- **Backend-first by design.** Production mode expects a server-initialized transaction (`authorization_url` + `reference`); your secret key never touches the client.

## Installation

```sh
flutter pub add flutter_paystack_modal
```

Then import it:

```dart
import 'package:flutter_paystack_modal/flutter_paystack_modal.dart';
```

### Requirements

| | Minimum |
| --- | --- |
| Flutter | 3.27 |
| Dart | 3.6 |
| Android | API 24 (`minSdk = 24`) |
| iOS | 13.0 |

### Android

Set `minSdk` to at least 24 in `android/app/build.gradle(.kts)`, and make sure the main `android/app/src/main/AndroidManifest.xml` (not just the debug one) has internet access:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

### iOS

Set the iOS deployment target to 13.0 or higher. No other setup is needed: Paystack's checkout is served over HTTPS.

### Callback URLs served over plain HTTP (development only)

Only if your `callbackUrl` is a plain `http://` address, such as a local dev server, do you need to allow cleartext traffic. On Android, add `android:usesCleartextTraffic="true"` to `<application>`. On iOS, add an `NSAppTransportSecurity` exception for that domain in `Info.plist`. Remove both before release.

## Usage

### Production (backend-initialized)

Your server calls `POST https://api.paystack.co/transaction/initialize` and returns the `authorization_url` and `reference` to your app. Pass your dashboard's `callbackUrl` so the WebView knows which redirect means "payment done" — if omitted, the package falls back to watching Paystack's standard `standard.paystack.co/close` URLs.

```dart
import 'package:flutter_paystack_modal/flutter_paystack_modal.dart';

// 1. Initialize via your backend
final result = await myApi.initializePayment(
  email: 'user@example.com',
  amountInKobo: 150000, // NGN 1,500
);

// 2. Build config
final config = PaystackConfig.withAuthUrl(
  publicKey: 'pk_live_...',
  authorizationUrl: result.authorizationUrl,
  email: 'user@example.com',
  amountInSubunit: 150000,
  reference: result.reference,
  callbackUrl: 'https://yourapp.com/payment/callback',
);

// 3. Show the sheet
await showPaystackPayment(
  context: context,
  config: config,
  title: 'Subscribe to Pro',
  description: 'Monthly plan — cancel anytime',
  onVerify: (ref) async {
    // Runs after Paystack's redirect, before onSuccess.
    // Throw here to signal verification failure.
    await myApi.verifyPayment(ref);
  },
  onSuccess: (ref) {
    // Paystack redirected AND your backend verified.
    Navigator.pushReplacementNamed(context, '/success');
  },
  onClosed: () {
    // User cancelled.
  },
  onError: (err) {
    // Verification threw, or something else went wrong.
  },
);
```

### Testing (inline mode)

<!-- Check inline mode against a Paystack test key before publishing. -->

```dart
final config = PaystackConfig.inline(
  publicKey: 'pk_test_...',
  email: 'test@example.com',
  amountInSubunit: 150000,
  reference: 'TXN_${DateTime.now().millisecondsSinceEpoch}',
);

await showPaystackPayment(
  context: context,
  config: config,
  onSuccess: (ref) => debugPrint('Success: $ref'),
  onClosed: () => debugPrint('Cancelled'),
);
```

## How callback interception works

Paystack always ends a transaction by redirecting the checkout WebView:

| Event     | URL                                                     |
| --------- | ------------------------------------------------------- |
| Success   | Your `callbackUrl`, or `https://standard.paystack.co/close` |
| Cancelled | `https://standard.paystack.co/cancel`                   |

The `NavigationDelegate` intercepts these in `onNavigationRequest` and fires the matching callback **before** the navigation happens — so callbacks fire even when the redirect target never loads.

## API reference

### `showPaystackPayment`

| Parameter     | Type                                   | Description                                             |
| ------------- | -------------------------------------- | ------------------------------------------------------- |
| `context`     | `BuildContext`                         | Required                                                |
| `config`      | `PaystackConfig`                       | Required — see constructors below                       |
| `title`       | `String?`                              | Sheet header title                                      |
| `description` | `String?`                              | Sheet subtitle                                          |
| `onVerify`    | `Future<void> Function(String ref)?`   | Runs after the success redirect. Throw to signal failure. |
| `onSuccess`   | `void Function(String ref)?`           | Runs after `onVerify` completes                         |
| `onClosed`    | `void Function()?`                     | Runs when the user cancels                              |
| `onError`     | `void Function(String error)?`         | Runs on any error                                       |

### `PaystackConfig.withAuthUrl` — production

```dart
PaystackConfig.withAuthUrl({
  required String publicKey,
  required String authorizationUrl, // from your backend
  required String email,
  required int amountInSubunit,
  required String reference,
  String? callbackUrl,              // your dashboard callback URL
  String currency = 'NGN',
})
```

### `PaystackConfig.inline` — testing

```dart
PaystackConfig.inline({
  required String publicKey,
  required String email,
  required int amountInSubunit,
  required String reference,
  String currency = 'NGN',
})
```

### Payment states

The sheet moves through the states of the sealed `PaymentState` class and handles each one for you:

| State | What the sheet does |
| --- | --- |
| `PaymentLoading` | Shows a loader while the checkout page loads (times out after 30 seconds) |
| `PaymentReady` | Checkout is interactive |
| `PaymentVerifying` | Paystack redirected; your `onVerify` is running |
| `PaymentSuccess` | Calls `onSuccess`, plays a short success animation, then closes |
| `PaymentCancelled` | Calls `onClosed` and closes |
| `PaymentError` | Calls `onError` and shows the message in a SnackBar |

## Example

A runnable app is in [`example/`](example/lib/main.dart).

## Issues and contributions

Bug reports and pull requests are welcome on [GitHub](https://github.com/Shegzzy/flutter_paystack_modal/issues).

## License

MIT. See [LICENSE](LICENSE).
