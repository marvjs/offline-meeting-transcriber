import 'package:flutter/material.dart';

/// Unlike showDialog, this waits for the route's overlay to be removed.
/// Callers may then read and dispose their form controllers safely.
Future<T?> showMeetingFormDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<T>(
    context: context,
    builder: builder,
    themes: InheritedTheme.capture(from: context, to: navigator.context),
    barrierColor: DialogTheme.of(context).barrierColor ?? Colors.black54,
  );
  final result = await navigator.push<T>(route);
  await route.completed;
  return result;
}
