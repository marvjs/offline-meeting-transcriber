import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

/// Defines the visual purpose of an [AppButton].
///
/// Variants are semantic rather than color-based, allowing the application
/// theme to determine the actual colors used in light and dark modes.
enum AppButtonVariant {
  /// The main call-to-action button.
  primary,

  /// A supporting call-to-action button.
  secondary,

  /// A lower-emphasis filled button.
  tonal,

  /// A button with a transparent background and visible border.
  outlined,

  /// A low-emphasis button without a background or border.
  text,

  /// A destructive action such as delete, remove, or revoke.
  destructive,
}

/// Defines the dimensions of an [AppButton].
enum AppButtonSize {
  /// A compact button.
  small,

  /// The default button size.
  medium,

  /// A larger, more prominent button.
  large,
}

/// {@template app_button}
/// A reusable, theme-aware application button.
///
/// The button uses semantic variants instead of fixed color names. Its colors
/// come from the nearest [ThemeData] and automatically adapt to the selected
/// application brand and brightness.
///
/// Example:
///
/// ```dart
/// AppButton.primary(
///   label: 'Continue',
///   onPressed: onContinue,
/// )
/// ```
///
/// A button is disabled when [onPressed] is `null` or [isLoading] is `true`.
/// {@endtemplate}
class AppButton extends StatelessWidget {
  /// Creates the internal representation of an application button.
  const AppButton._({
    required this.variant,
    required this.child,
    this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.fullWidth = true,
    this.autofocus = false,
    this.focusNode,
    this.tooltip,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// Creates the application's main call-to-action button.
  ///
  /// Uses [ColorScheme.primary] and [ColorScheme.onPrimary].
  AppButton.primary({
    required String label,
    VoidCallback? onPressed,
    Widget? leadingIcon,
    Widget? trailingIcon,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool fullWidth = true,
    bool autofocus = false,
    FocusNode? focusNode,
    String? tooltip,
    String? semanticLabel,
    ButtonStyle? style,
    Key? key,
  }) : this._(
         key: key,
         variant: AppButtonVariant.primary,
         onPressed: onPressed,
         leadingIcon: leadingIcon,
         trailingIcon: trailingIcon,
         size: size,
         isLoading: isLoading,
         fullWidth: fullWidth,
         autofocus: autofocus,
         focusNode: focusNode,
         tooltip: tooltip,
         semanticLabel: semanticLabel ?? label,
         style: style,
         child: Text(label),
       );

  /// Creates a supporting call-to-action button.
  ///
  /// Uses [ColorScheme.secondary] and [ColorScheme.onSecondary].
  AppButton.secondary({
    required String label,
    VoidCallback? onPressed,
    Widget? leadingIcon,
    Widget? trailingIcon,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool fullWidth = true,
    bool autofocus = false,
    FocusNode? focusNode,
    String? tooltip,
    String? semanticLabel,
    ButtonStyle? style,
    Key? key,
  }) : this._(
         key: key,
         variant: AppButtonVariant.secondary,
         onPressed: onPressed,
         leadingIcon: leadingIcon,
         trailingIcon: trailingIcon,
         size: size,
         isLoading: isLoading,
         fullWidth: fullWidth,
         autofocus: autofocus,
         focusNode: focusNode,
         tooltip: tooltip,
         semanticLabel: semanticLabel ?? label,
         style: style,
         child: Text(label),
       );

  /// Creates a lower-emphasis filled button.
  ///
  /// Uses [ColorScheme.secondaryContainer] and
  /// [ColorScheme.onSecondaryContainer].
  AppButton.tonal({
    required String label,
    VoidCallback? onPressed,
    Widget? leadingIcon,
    Widget? trailingIcon,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool fullWidth = true,
    bool autofocus = false,
    FocusNode? focusNode,
    String? tooltip,
    String? semanticLabel,
    ButtonStyle? style,
    Key? key,
  }) : this._(
         key: key,
         variant: AppButtonVariant.tonal,
         onPressed: onPressed,
         leadingIcon: leadingIcon,
         trailingIcon: trailingIcon,
         size: size,
         isLoading: isLoading,
         fullWidth: fullWidth,
         autofocus: autofocus,
         focusNode: focusNode,
         tooltip: tooltip,
         semanticLabel: semanticLabel ?? label,
         style: style,
         child: Text(label),
       );

  /// Creates a transparent button with a visible outline.
  ///
  /// Uses [ColorScheme.primary] for its foreground and
  /// [ColorScheme.outline] for its border.
  AppButton.outlined({
    required String label,
    VoidCallback? onPressed,
    Widget? leadingIcon,
    Widget? trailingIcon,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool fullWidth = true,
    bool autofocus = false,
    FocusNode? focusNode,
    String? tooltip,
    String? semanticLabel,
    ButtonStyle? style,
    Key? key,
  }) : this._(
         key: key,
         variant: AppButtonVariant.outlined,
         onPressed: onPressed,
         leadingIcon: leadingIcon,
         trailingIcon: trailingIcon,
         size: size,
         isLoading: isLoading,
         fullWidth: fullWidth,
         autofocus: autofocus,
         focusNode: focusNode,
         tooltip: tooltip,
         semanticLabel: semanticLabel ?? label,
         style: style,
         child: Text(label),
       );

  /// Creates a low-emphasis button without a background or border.
  AppButton.text({
    required String label,
    VoidCallback? onPressed,
    Widget? leadingIcon,
    Widget? trailingIcon,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool fullWidth = false,
    bool autofocus = false,
    FocusNode? focusNode,
    String? tooltip,
    String? semanticLabel,
    ButtonStyle? style,
    Key? key,
  }) : this._(
         key: key,
         variant: AppButtonVariant.text,
         onPressed: onPressed,
         leadingIcon: leadingIcon,
         trailingIcon: trailingIcon,
         size: size,
         isLoading: isLoading,
         fullWidth: fullWidth,
         autofocus: autofocus,
         focusNode: focusNode,
         tooltip: tooltip,
         semanticLabel: semanticLabel ?? label,
         style: style,
         child: Text(label),
       );

  /// Creates a destructive action button.
  ///
  /// Use this for actions such as delete, remove, revoke, or permanently
  /// discard.
  ///
  /// Uses [ColorScheme.error] and [ColorScheme.onError].
  AppButton.destructive({
    required String label,
    VoidCallback? onPressed,
    Widget? leadingIcon,
    Widget? trailingIcon,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool fullWidth = true,
    bool autofocus = false,
    FocusNode? focusNode,
    String? tooltip,
    String? semanticLabel,
    ButtonStyle? style,
    Key? key,
  }) : this._(
         key: key,
         variant: AppButtonVariant.destructive,
         onPressed: onPressed,
         leadingIcon: leadingIcon,
         trailingIcon: trailingIcon,
         size: size,
         isLoading: isLoading,
         fullWidth: fullWidth,
         autofocus: autofocus,
         focusNode: focusNode,
         tooltip: tooltip,
         semanticLabel: semanticLabel ?? label,
         style: style,
         child: Text(label),
       );

  /// Creates a primary button with an unrestricted child.
  ///
  /// Prefer [AppButton.primary] for ordinary text buttons. Use this constructor
  /// when the button requires custom content that cannot be represented by a
  /// label with leading or trailing icons.
  const AppButton.custom({
    required Widget child,
    VoidCallback? onPressed,
    AppButtonVariant variant = AppButtonVariant.primary,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool fullWidth = true,
    bool autofocus = false,
    FocusNode? focusNode,
    String? tooltip,
    String? semanticLabel,
    ButtonStyle? style,
    Key? key,
  }) : this._(
         key: key,
         variant: variant,
         child: child,
         onPressed: onPressed,
         size: size,
         isLoading: isLoading,
         fullWidth: fullWidth,
         autofocus: autofocus,
         focusNode: focusNode,
         tooltip: tooltip,
         semanticLabel: semanticLabel,
         style: style,
       );

  /// The semantic visual variant of the button.
  final AppButtonVariant variant;

  /// The dimensions of the button.
  final AppButtonSize size;

  /// The primary content displayed by the button.
  final Widget child;

  /// An optional widget displayed before [child].
  final Widget? leadingIcon;

  /// An optional widget displayed after [child].
  final Widget? trailingIcon;

  /// Called when the button is pressed.
  ///
  /// The button is disabled when this is `null`.
  final VoidCallback? onPressed;

  /// Whether the button should display a loading indicator.
  ///
  /// When `true`, the button is disabled to prevent repeated actions.
  final bool isLoading;

  /// Whether the button should occupy all available horizontal space.
  final bool fullWidth;

  /// Whether the button should receive focus when first displayed.
  final bool autofocus;

  /// An optional focus node for controlling keyboard focus.
  final FocusNode? focusNode;

  /// Optional tooltip displayed when the user long-presses or hovers.
  final String? tooltip;

  /// Optional accessibility label.
  final String? semanticLabel;

  /// Optional per-instance style override.
  ///
  /// Prefer configuring the global button themes in [AppTheme]. This should
  /// only be used for exceptional cases.
  final ButtonStyle? style;

  bool get _isEnabled => onPressed != null && !isLoading;

  double get _height {
    return switch (size) {
      AppButtonSize.small => 40,
      AppButtonSize.medium => 56,
      AppButtonSize.large => 64,
    };
  }

  EdgeInsetsGeometry get _padding {
    return switch (size) {
      AppButtonSize.small => const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      AppButtonSize.medium => const EdgeInsets.symmetric(
        horizontal: AppSpacing.xlg,
        vertical: AppSpacing.lg,
      ),
      AppButtonSize.large => const EdgeInsets.symmetric(
        horizontal: AppSpacing.xlg,
        vertical: AppSpacing.lg,
      ),
    };
  }

  double get _iconSize {
    return switch (size) {
      AppButtonSize.small => 18,
      AppButtonSize.medium => 20,
      AppButtonSize.large => 24,
    };
  }

  double get _loadingIndicatorSize {
    return switch (size) {
      AppButtonSize.small => 16,
      AppButtonSize.medium => 20,
      AppButtonSize.large => 24,
    };
  }

  ButtonStyle _sizeStyle() {
    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(fullWidth ? double.infinity : 0, _height),
      ),
      maximumSize: WidgetStatePropertyAll(Size(double.infinity, _height)),
      padding: WidgetStatePropertyAll(_padding),

      // These properties take direct values.
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );
  }

  ButtonStyle _variantStyle(ColorScheme colorScheme) {
    return switch (variant) {
      AppButtonVariant.primary => const ButtonStyle(),
      AppButtonVariant.secondary => ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.12);
          }

          return colorScheme.secondary;
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.38);
          }

          return colorScheme.onSecondary;
        }),
        overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) {
            return colorScheme.onSecondary.withValues(alpha: 0.12);
          }

          if (states.contains(WidgetState.hovered)) {
            return colorScheme.onSecondary.withValues(alpha: 0.08);
          }

          if (states.contains(WidgetState.focused)) {
            return colorScheme.onSecondary.withValues(alpha: 0.10);
          }

          return null;
        }),
      ),
      AppButtonVariant.tonal => ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.12);
          }

          return colorScheme.secondaryContainer;
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.38);
          }

          return colorScheme.onSecondaryContainer;
        }),
        overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) {
            return colorScheme.onSecondaryContainer.withValues(alpha: 0.12);
          }

          if (states.contains(WidgetState.hovered)) {
            return colorScheme.onSecondaryContainer.withValues(alpha: 0.08);
          }

          if (states.contains(WidgetState.focused)) {
            return colorScheme.onSecondaryContainer.withValues(alpha: 0.10);
          }

          return null;
        }),
      ),
      AppButtonVariant.outlined => const ButtonStyle(),
      AppButtonVariant.text => const ButtonStyle(),
      AppButtonVariant.destructive => ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.12);
          }

          return colorScheme.error;
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.38);
          }

          return colorScheme.onError;
        }),
        overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) {
            return colorScheme.onError.withValues(alpha: 0.12);
          }

          if (states.contains(WidgetState.hovered)) {
            return colorScheme.onError.withValues(alpha: 0.08);
          }

          if (states.contains(WidgetState.focused)) {
            return colorScheme.onError.withValues(alpha: 0.10);
          }

          return null;
        }),
      ),
    };
  }


  Widget _buildContent(ColorScheme colorScheme) {
    if (isLoading) {
      return SizedBox.square(
        dimension: _loadingIndicatorSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: colorScheme.onSurface.withValues(alpha: 0.38),
        ),
      );
    }

    final content = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leadingIcon != null) ...[
          IconTheme(
            data: IconThemeData(size: _iconSize),
            child: leadingIcon!,
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(child: child),
        if (trailingIcon != null) ...[
          const SizedBox(width: AppSpacing.sm),
          IconTheme(
            data: IconThemeData(size: _iconSize),
            child: trailingIcon!,
          ),
        ],
      ],
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: content,
    );
  }

  Widget _buildButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final content = _buildContent(colorScheme);
    final effectiveStyle = _sizeStyle()
        .merge(_variantStyle(colorScheme))
        .merge(style);

    final effectiveOnPressed = _isEnabled ? onPressed : null;

    return switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: effectiveOnPressed,
        autofocus: autofocus,
        focusNode: focusNode,
        style: effectiveStyle,
        child: content,
      ),
      AppButtonVariant.secondary => FilledButton(
        onPressed: effectiveOnPressed,
        autofocus: autofocus,
        focusNode: focusNode,
        style: effectiveStyle,
        child: content,
      ),
      AppButtonVariant.tonal => FilledButton.tonal(
        onPressed: effectiveOnPressed,
        autofocus: autofocus,
        focusNode: focusNode,
        style: effectiveStyle,
        child: content,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: effectiveOnPressed,
        autofocus: autofocus,
        focusNode: focusNode,
        style: effectiveStyle,
        child: content,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: effectiveOnPressed,
        autofocus: autofocus,
        focusNode: focusNode,
        style: effectiveStyle,
        child: content,
      ),
      AppButtonVariant.destructive => FilledButton(
        onPressed: effectiveOnPressed,
        autofocus: autofocus,
        focusNode: focusNode,
        style: effectiveStyle,
        child: content,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    Widget button = Semantics(
      button: true,
      enabled: _isEnabled,
      label: semanticLabel,
      child: _buildButton(context),
    );

    if (tooltip case final tooltip?) {
      button = Tooltip(message: tooltip, child: button);
    }

    return button;
  }
}
