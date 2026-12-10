import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

/// {@template app_back_button}
/// A theme-aware back button used throughout the application.
///
/// By default, the icon uses the current theme's
/// [ColorScheme.onSurface] color.
///
/// When [onPressed] is not provided, the button attempts to navigate back
/// using [Navigator.maybePop].
/// {@endtemplate}
class AppBackButton extends StatelessWidget {
  /// Creates a theme-aware back button.
  const AppBackButton({
    this.onPressed,
    this.color,
    this.tooltip,
    super.key,
  });

  /// Creates a back button intended for placement on a dark or photographic
  /// surface.
  ///
  /// Prefer the default constructor whenever the button is displayed on a
  /// standard themed surface.
  const AppBackButton.light({
    this.onPressed,
    this.tooltip,
    super.key,
  }) : color = AppColors.white;

  /// Called when the back button is pressed.
  ///
  /// When omitted, the nearest [Navigator] attempts to pop the current route.
  final VoidCallback? onPressed;

  /// Optional icon color override.
  ///
  /// When omitted, [ColorScheme.onSurface] is used.
  final Color? color;

  /// Optional tooltip for the back action.
  ///
  /// When omitted, Flutter's localized back button tooltip is used.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveColor = color ?? colorScheme.onSurface;

    return IconButton(
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      color: effectiveColor,
      tooltip:
          tooltip ?? MaterialLocalizations.of(context).backButtonTooltip,
      icon: Assets.icons.backIcon.svg(
        colorFilter: ColorFilter.mode(
          effectiveColor,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}