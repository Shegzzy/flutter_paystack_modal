## 1.1.0

* First release on pub.dev.
* New main import: `package:flutter_paystack_modal/flutter_paystack_modal.dart`. The old `paystack_bottomsheet.dart` import still works but is deprecated.
* Minimum versions are now Dart 3.6 and Flutter 3.27, which the code already needed (`Color.withValues`, `PopScope.onPopInvokedWithResult`, `webview_flutter` 4.10).
* Added an `example/` app.
* README: platform setup (Android minSdk 24, iOS 13), `PaymentCancelled` documented, install snippet updated.
* Added `repository`, `issue_tracker` and `topics` to `pubspec.yaml`.

## 1.0.5

* Added the MIT license.

## 1.0.4

* Changelog updates.

## 1.0.3

* Corrected the homepage URL in `pubspec.yaml`.

## 1.0.2

* Renamed the package to `flutter_paystack_modal` and expanded the README.

## 1.0.1

* Documentation improvements and naming cleanup.

## 1.0.0

* Initial release.
* Paystack checkout inside a bottom-sheet modal, built on `webview_flutter`.
* Navigation-layer redirect interception for reliable `onSuccess` / `onClosed` / `onError` callbacks.
* `onVerify` hook for server-side transaction verification before `onSuccess` fires.
* Two modes: `PaystackConfig.withAuthUrl` (backend-initialized, production) and `PaystackConfig.inline` (testing).
* Sealed `PaymentState` model for exhaustive UI state handling.
