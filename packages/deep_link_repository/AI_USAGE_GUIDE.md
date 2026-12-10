# AI Usage Guide: Deep Link Repository

## Context
The `DeepLinkRepository` captures external URLs (App Links, Universal Links, Custom Schemes) used to open the app. The infrastructure is already fully wired up: the repository is injected globally, `AppBloc` listens to it, and `DeepLinkListener` handles global state changes. 

**DO NOT generate setup code (e.g., modifying `main.dart` or `AppBloc` initialization). That is already done.**

## Strict Architectural Rules

### 1. EXTERNAL ENTRY ONLY
Deep Links are strictly for **external app openings** (e.g., clicking a link in an email, opening from a push notification, or returning from an external payment gateway like Stripe/Flutterwave). 
**NEVER** use Deep Links for internal app navigation. Internal navigation must always use standard Flutter `Navigator.of(context).push(...)`.

### 2. Clearing the State
Whenever a deep link is consumed by the UI, you MUST dispatch `AppDeepLinkHandled()` to the `AppBloc` to clear the URI from state and prevent infinite navigation loops on widget rebuilds.

---

## How to Implement Deep Link Features

Depending on the feature requirements, use one of the two approaches below.

### Approach 1: Global Routing (Modifying `DeepLinkListener`)
When an external link should navigate the user to a specific page (e.g., opening a specific Todo from an email, or applying a promo code), modify the existing `DeepLinkListener` widget.

**Location:** `lib/app/view/deep_link_listener.dart`

**Implementation Standard:**
```dart
// Inside DeepLinkListener's listener function:
listener: (context, state) {
  final uri = state.deepLinkUri;
  if (uri == null) return;

  // Example A: Navigating to a specific item from an email link
  // URL: myapp://todos?id=123
  if (uri.path.contains('todos')) {
    final todoId = uri.queryParameters['id'];
    if (todoId != null) {
      Navigator.of(context).push(EditTodoPage.route(todoId: todoId));
    }
  }

  // Example B: Applying a promo code from a marketing link
  // URL: myapp://promo?code=SUMMER50
  if (uri.path.contains('promo')) {
    final code = uri.queryParameters['code'];
    if (code != null) {
      Navigator.of(context).push(PromoPage.route(code: code));
    }
  }

  // MANDATORY: Clear the URI after handling navigation
  context.read<AppBloc>().add(const AppDeepLinkHandled());
}
```

### Approach 2: Feature-Specific Awaiting (Using Repository in a BLoC)
When a specific feature (like a Checkout flow) is actively waiting for an external callback (e.g., returning from a web-based payment gateway like NowPayments or Flutterwave), inject the `DeepLinkRepository` directly into that feature's BLoC and filter the stream.

**Implementation Standard:**
```dart
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc({
    required DeepLinkRepository deepLinkRepository,
  }) : super(const PaymentState()) {
    
    // Listen directly to the repository stream to catch the payment callback
    _deepLinkSub = deepLinkRepository.deepLinkStream
        .where((uri) => uri.path.contains('payment_callback'))
        .listen((uri) {
           final status = uri.queryParameters['status']; // e.g., 'success' or 'failed'
           add(PaymentCallbackReceived(status));
        });
  }

  late StreamSubscription<Uri> _deepLinkSub;

  @override
  Future<void> close() {
    _deepLinkSub.cancel();
    return super.close();
  }
}
```