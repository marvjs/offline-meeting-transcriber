import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';

/// {@template network_error}
/// Displays a theme-aware network error message with an optional retry action.
///
/// When [onRetry] is null, the retry button is not displayed.
/// {@endtemplate}
class NetworkError extends StatelessWidget {
  /// {@macro network_error}
  const NetworkError({
    this.onRetry,
    super.key,
  });

  /// Called when the retry button is pressed.
  ///
  /// When null, the retry button is not displayed.
  final VoidCallback? onRetry;

  /// Creates a route that displays [NetworkError] inside a [Scaffold].
  static Route<void> route({
    VoidCallback? onRetry,
  }) {
    return MaterialPageRoute<void>(
      builder: (context) {
        return Scaffold(
          appBar: AppBar(
            leading: const AppBackButton(),
          ),
          body: NetworkError(
            onRetry: onRetry,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxlg),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    constraints.maxHeight - (AppSpacing.xxlg * 2),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 480,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        image: true,
                        label: l10n.networkError,
                        child: ExcludeSemantics(
                          child: Icon(
                            Icons.wifi_off_rounded,
                            size: 80,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xlg),
                      Text(
                        l10n.networkError,
                        textAlign: TextAlign.center,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (onRetry != null) ...[
                        const SizedBox(height: AppSpacing.xxlg),
                        AppButton.primary(
                          label: l10n.networkErrorButton,
                          leadingIcon: const Icon(
                            Icons.refresh_rounded,
                          ),
                          onPressed: onRetry,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}