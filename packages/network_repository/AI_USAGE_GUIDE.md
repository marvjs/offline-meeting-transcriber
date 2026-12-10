# AI Usage Guide: Network Repository & State

## Checking Connectivity Before Actions
Because the entire app's connectivity state is maintained in `AppBloc`, UI components should read `isOffline` from the state BEFORE dispatching events that require the internet (like purchases).

**Example:**
```dart
final isOffline = context.read<AppBloc>().state.isOffline;
if (isOffline) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(l10n.internetRequiredMessage)),
  );
  return;
}
context.read<PurchaseBloc>().add(const PurchaseRequested());