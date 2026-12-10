import 'package:flutter/material.dart';

/// {@template app_progress_indicator}
/// A compact, theme-aware circular progress indicator.
///
/// When [value] is null, the indicator displays indeterminate progress.
/// When [value] is provided, it must be between 0 and 1.
///
/// The indicator does not draw a background. The parent widget is responsible
/// for providing any surrounding surface, overlay, or layout.
/// {@endtemplate}
class AppProgressIndicator extends StatelessWidget {
  /// {@macro app_progress_indicator}
  const AppProgressIndicator({
    this.value,
    this.color,
    this.backgroundColor,
    this.size = 24,
    this.strokeWidth = 3,
    this.semanticsLabel,
    this.semanticsValue,
    super.key,
  }) : assert(
          value == null || (value >= 0 && value <= 1),
          'value must be null or between 0 and 1.',
        ),
        assert(size > 0, 'size must be greater than zero.'),
        assert(
          strokeWidth > 0,
          'strokeWidth must be greater than zero.',
        );

  /// The current progress value.
  ///
  /// Must be between 0 and 1. When null, the indicator is indeterminate.
  final double? value;

  /// Optional progress indicator color.
  ///
  /// When null, the color comes from the application's
  /// [ProgressIndicatorThemeData].
  final Color? color;

  /// Optional color of the circular track behind the indicator.
  ///
  /// When null, the track color comes from the application's
  /// [ProgressIndicatorThemeData].
  final Color? backgroundColor;

  /// The width and height of the indicator.
  final double size;

  /// The width of the progress indicator stroke.
  final double strokeWidth;

  /// Accessibility label describing what is loading.
  final String? semanticsLabel;

  /// Accessibility value describing the current progress.
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        value: value,
        color: color,
        backgroundColor: backgroundColor,
        strokeWidth: strokeWidth,
        semanticsLabel: semanticsLabel,
        semanticsValue: semanticsValue,
      ),
    );
  }
}