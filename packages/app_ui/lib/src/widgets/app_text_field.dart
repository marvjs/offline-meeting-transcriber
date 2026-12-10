import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// {@template app_text_field}
/// A theme-aware application text field with an optional label, supporting
/// text, date, search, password, and multiline input.
///
/// The component uses the application's design tokens and inherits its surface
/// and text colors from the active [ThemeData].
/// {@endtemplate}
class AppTextField extends StatelessWidget {
  /// {@macro app_text_field}
  const AppTextField({
    super.key,
    this.initialValue,
    this.autoFillHints,
    this.controller,
    this.focusNode,
    this.inputFormatters,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.readOnly = false,
    this.enabled = true,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefix,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.onTapOutside,
    this.validator,
    this.obscureText = false,
    this.enableInteractiveSelection = true,
    this.autofocus = false,
    this.expands = false,
    this.showRequiredIndicator = false,
    this.semanticLabel,
  }) : assert(
         controller == null || initialValue == null,
         'initialValue cannot be used when a controller is provided.',
       ),
       assert(
         maxLines == null || maxLines > 0,
         'maxLines must be greater than zero.',
       ),
       assert(
         minLines == null || minLines > 0,
         'minLines must be greater than zero.',
       ),
       assert(
         minLines == null || maxLines == null || minLines <= maxLines,
         'minLines cannot be greater than maxLines.',
       ),
       assert(
         !expands || maxLines == null,
         'maxLines must be null when expands is true.',
       ),
       assert(
         !expands || minLines == null,
         'minLines must be null when expands is true.',
       ),
       assert(
         !showRequiredIndicator || (labelText != null && labelText != ''),
         'A labelText is required when showRequiredIndicator is true.',
       );

  /// The initial value used when no [controller] is supplied.
  final String? initialValue;

  /// Autofill hints associated with the field.
  final Iterable<String>? autoFillHints;

  /// Controls the text being edited.
  final TextEditingController? controller;

  /// Controls focus for the field.
  final FocusNode? focusNode;

  /// Optional input validation and formatting rules.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether automatic spelling correction is enabled.
  final bool autocorrect;

  /// Whether input suggestions are enabled.
  final bool enableSuggestions;

  /// Whether the field prevents text editing.
  final bool readOnly;

  /// Whether the field accepts interaction.
  final bool enabled;

  /// Persistent label displayed above the input.
  final String? labelText;

  /// Hint displayed inside an empty input.
  final String? hintText;

  /// Supporting guidance displayed below the input.
  final String? helperText;

  /// Validation error displayed below the input.
  final String? errorText;

  /// Widget displayed before the editable text.
  final Widget? prefix;

  /// Widget displayed after the editable text.
  final Widget? suffix;

  /// Keyboard type used for text entry.
  final TextInputType? keyboardType;

  /// Action displayed by the platform keyboard.
  final TextInputAction? textInputAction;

  /// Capitalization behavior for typed input.
  final TextCapitalization textCapitalization;

  /// Horizontal text alignment.
  final TextAlign textAlign;

  /// Maximum number of visible lines.
  final int? maxLines;

  /// Minimum number of visible lines.
  final int? minLines;

  /// Maximum permitted character count.
  final int? maxLength;

  /// Called whenever the field value changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the field.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing is completed.
  final VoidCallback? onEditingComplete;

  /// Called when the field is tapped.
  final VoidCallback? onTap;

  /// Called when a pointer taps outside the field.
  final TapRegionCallback? onTapOutside;

  /// Form validation callback.
  final FormFieldValidator<String>? validator;

  /// Whether entered characters are concealed.
  final bool obscureText;

  /// Whether selection handles and the selection menu are enabled.
  final bool enableInteractiveSelection;

  /// Whether the field requests focus when first displayed.
  final bool autofocus;

  /// Whether the field expands to fill its parent.
  final bool expands;

  /// Whether a required indicator is shown beside [labelText].
  final bool showRequiredIndicator;

  /// Optional accessibility label that overrides the generated semantics.
  final String? semanticLabel;

  bool get _hasLabel => labelText != null && labelText!.trim().isNotEmpty;

  bool get _hasSupportingContent =>
      (helperText != null && helperText!.trim().isNotEmpty) ||
      (errorText != null && errorText!.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final enabledFillColor = colorScheme.surfaceContainerHighest;

    final disabledFillColor = colorScheme.surfaceContainerHighest.withAlpha(
      120,
    );

    final effectiveFillColor = enabled ? enabledFillColor : disabledFillColor;

    final effectiveKeyboardType =
        keyboardType ??
        (maxLines == 1 ? TextInputType.text : TextInputType.multiline);

    final effectiveTextInputAction =
        textInputAction ??
        (maxLines == 1 ? TextInputAction.done : TextInputAction.newline);

    final effectiveSemanticLabel = semanticLabel ?? labelText ?? hintText;

    return Semantics(
      textField: true,
      enabled: enabled,
      readOnly: readOnly,
      label: effectiveSemanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_hasLabel) ...[
            _AppTextFieldLabel(
              label: labelText!.trim(),
              showRequiredIndicator: showRequiredIndicator,
              enabled: enabled,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          TextSelectionTheme(
            data: TextSelectionThemeData(
              cursorColor: colorScheme.primary,
              selectionColor: colorScheme.primary.withAlpha(70),
              selectionHandleColor: colorScheme.primary,
            ),
            child: TextFormField(
              key: key,
              initialValue: initialValue,
              controller: controller,
              focusNode: focusNode,
              inputFormatters: inputFormatters,
              keyboardType: effectiveKeyboardType,
              textInputAction: effectiveTextInputAction,
              textCapitalization: textCapitalization,
              textAlign: textAlign,
              autocorrect: autocorrect,
              enableSuggestions: enableSuggestions,
              readOnly: readOnly,
              enabled: enabled,
              autofillHints: autoFillHints,
              autofocus: autofocus,
              maxLines: obscureText ? 1 : maxLines,
              minLines: obscureText ? 1 : minLines,
              maxLength: maxLength,
              expands: expands,
              cursorColor: colorScheme.primary,
              cursorErrorColor: colorScheme.error,
              enableInteractiveSelection: enableInteractiveSelection,
              obscureText: obscureText,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: enabled
                    ? colorScheme.onSurface
                    : colorScheme.onSurface.withAlpha(95),
              ),
              onChanged: onChanged,
              onFieldSubmitted: onSubmitted,
              onEditingComplete: onEditingComplete,
              onTap: onTap,
              onTapOutside:
                  onTapOutside ??
                  (_) {
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
              validator: validator,
              decoration: InputDecoration(
                hintText: hintText,
                helperText: helperText,
                errorText: errorText,
                prefixIcon: prefix,
                suffixIcon: suffix,
                filled: true,
                fillColor: effectiveFillColor,
                hoverColor: effectiveFillColor,
                hintStyle: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                helperStyle: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                errorStyle: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.error,
                ),
                prefixIconColor: colorScheme.onSurfaceVariant,
                suffixIconColor: colorScheme.onSurfaceVariant,
                prefixIconConstraints: const BoxConstraints(
                  minWidth: AppSpacing.xxlg,
                  minHeight: AppSpacing.xxlg,
                ),
                suffixIconConstraints: const BoxConstraints(
                  minWidth: AppSpacing.xxlg,
                  minHeight: AppSpacing.xxlg,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: maxLines == 1 ? AppSpacing.md : AppSpacing.lg,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                  borderSide: BorderSide(
                    color: colorScheme.primary,
                    width: AppSpacing.xxs,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                  borderSide: BorderSide(color: colorScheme.error),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                  borderSide: BorderSide(
                    color: colorScheme.error,
                    width: AppSpacing.xxs,
                  ),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                  borderSide: BorderSide(
                    color: colorScheme.outlineVariant.withAlpha(100),
                  ),
                ),
                errorMaxLines: 3,
                helperMaxLines: 3,
              ),
            ),
          ),
          if (!_hasLabel && !_hasSupportingContent) const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _AppTextFieldLabel extends StatelessWidget {
  const _AppTextFieldLabel({
    required this.label,
    required this.showRequiredIndicator,
    required this.enabled,
  });

  final String label;
  final bool showRequiredIndicator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      color: enabled ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
      fontWeight: AppFontWeight.semiBold,
    );

    if (!showRequiredIndicator) {
      return Text(label, style: labelStyle);
    }

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: label, style: labelStyle),
          TextSpan(
            text: ' *',
            style: labelStyle?.copyWith(color: colorScheme.error),
          ),
        ],
      ),
    );
  }
}
