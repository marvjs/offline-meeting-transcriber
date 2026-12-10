import 'package:flutter/material.dart';

/// Raw, application-independent colors used by the App UI package.
///
/// Widgets should not read brand colors directly from this class.
/// Application widgets should normally use:
///
/// ```dart
/// final colors = Theme.of(context).colorScheme;
/// ```
///
/// Example:
///
/// ```dart
/// colors.primary;
/// colors.onPrimary;
/// colors.surface;
/// colors.onSurface;
/// colors.error;
/// ```
abstract final class AppColors {
  const AppColors._();

  // ---------------------------------------------------------------------------
  // Base colors
  // ---------------------------------------------------------------------------

  /// Absolute black.
  static const Color black = Color(0xFF000000);

  /// Absolute white.
  static const Color white = Color(0xFFFFFFFF);

  /// Fully transparent.
  static const Color transparent = Color(0x00000000);

  // ---------------------------------------------------------------------------
  // Default brand configuration
  // ---------------------------------------------------------------------------

  /// Default brand seed used when an application does not provide one.
  ///
  /// A consuming application can replace this through [AppTheme].
  static const Color defaultSeed = Color(0xFF3898EC);

  /// Optional default secondary brand color.
  ///
  /// This is only used when explicitly passed into the theme configuration.
  static const Color defaultSecondary = Color(0xFF963F6E);

  /// Optional default tertiary brand color.
  ///
  /// This can be used for complementary accents when required.
  static const Color defaultTertiary = Color(0xFF00677F);

  // ---------------------------------------------------------------------------
  // Feedback colors
  // ---------------------------------------------------------------------------

  /// Color associated with successful actions and states.
  static const Color success = Color(0xFF2E7D32);

  /// Color displayed on top of [success].
  static const Color onSuccess = white;

  /// Color associated with warnings and cautionary states.
  static const Color warning = Color(0xFFF57C00);

  /// Color displayed on top of [warning].
  static const Color onWarning = black;

  /// Color associated with informational states.
  static const Color info = Color(0xFF0277BD);

  /// Color displayed on top of [info].
  static const Color onInfo = white;

  /// Default error seed.
  ///
  /// The generated [ColorScheme] will derive its error containers and
  /// contrasting error colors from this value.
  static const Color error = Color(0xFFB3261E);
}