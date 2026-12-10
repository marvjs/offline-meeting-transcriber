import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

/// {@template app_switch}
/// A theme-aware switch with an optional status label.
///
/// The switch gets its colors from [SwitchThemeData] and automatically adapts
/// to the application's active color scheme and brightness.
///
/// The switch is disabled when [onChanged] is null.
/// {@endtemplate}
class AppSwitch extends StatelessWidget {
  /// {@macro app_switch}
  const AppSwitch({
    required this.value,
    required this.onChanged,
    this.onText,
    this.offText,
    this.semanticLabel,
    this.showText = true,
    super.key,
  });

  /// Whether the switch is currently selected.
  final bool value;

  /// Called when the switch value changes.
  ///
  /// When null, the switch is disabled.
  final ValueChanged<bool>? onChanged;

  /// Text displayed when [value] is true.
  final String? onText;

  /// Text displayed when [value] is false.
  final String? offText;

  /// An optional accessibility label describing the setting controlled by
  /// this switch.
  ///
  /// For example:
  ///
  /// ```dart
  /// semanticLabel: 'Enable notifications'
  /// ```
  final String? semanticLabel;

  /// Whether the current on or off text should be displayed.
  ///
  /// Defaults to true. No text is rendered when the active text is null or
  /// empty.
  final bool showText;

  String? get _currentText {
    if (!showText) {
      return null;
    }

    final text = value ? onText : offText;

    if (text == null || text.trim().isEmpty) {
      return null;
    }

    return text;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currentText = _currentText;

    final switchWidget = Switch(
      value: value,
      onChanged: onChanged,
    );

    return Semantics(
      container: true,
      toggled: value,
      enabled: onChanged != null,
      label: semanticLabel,
      value: currentText,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (currentText != null) ...[
            Text(
              currentText,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: onChanged == null
                        ? colorScheme.onSurface.withValues(alpha: 0.38)
                        : colorScheme.onSurface,
                  ),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          ExcludeSemantics(
            excluding: semanticLabel != null,
            child: switchWidget,
          ),
        ],
      ),
    );
  }
}
