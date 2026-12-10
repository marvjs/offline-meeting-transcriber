import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

/// {@template app_email_text_field}
/// A theme-aware text field for entering an email address.
///
/// The field configures the appropriate keyboard, autofill hint,
/// capitalization, and autocorrect behavior for email input.
/// {@endtemplate}
class AppEmailTextField extends StatelessWidget {
  /// {@macro app_email_text_field}
  const AppEmailTextField({
    this.controller,
    this.focusNode,
    this.hintText,
    this.labelText,
    this.helperText,
    this.errorText,
    this.suffix,
    this.readOnly = false,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.next,
    super.key,
  });

  /// Controls the text being edited.
  final TextEditingController? controller;

  /// Controls the keyboard focus for this field.
  final FocusNode? focusNode;

  /// Text that suggests what sort of input the field accepts.
  final String? hintText;

  /// Descriptive text displayed with the field.
  final String? labelText;

  /// Supporting text displayed below the field.
  final String? helperText;

  /// Error text displayed below the field.
  ///
  /// When non-null, the field is presented in its error state.
  final String? errorText;

  /// A widget displayed after the editable part of the field.
  final Widget? suffix;

  /// Whether the field is read-only.
  final bool readOnly;

  /// Whether the field accepts user interaction.
  final bool enabled;

  /// Whether the field should receive focus when first displayed.
  final bool autofocus;

  /// Called whenever the field's value changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the field.
  final ValueChanged<String>? onSubmitted;

  /// The action button displayed by the software keyboard.
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hintText,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      keyboardType: TextInputType.emailAddress,
      textInputAction: textInputAction,
      autoFillHints: const [
        AutofillHints.email,
      ],
      textCapitalization: TextCapitalization.none,
      autocorrect: false,
      enableSuggestions: false,
      autofocus: autofocus,
      enabled: enabled,
      readOnly: readOnly,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      prefix: const Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
        ),
        child: Icon(
          Icons.email_outlined,
          size: 24,
        ),
      ),
      suffix: suffix,
    );
  }
}