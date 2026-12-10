import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_meeting_transcriber/app/app.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';

/// {@template maintenance_page}
/// Displayed when the application is temporarily unavailable for maintenance.
/// {@endtemplate}
class MaintenancePage extends StatelessWidget {
  /// {@macro maintenance_page}
  const MaintenancePage({
    super.key,
  });

  /// Creates a route page for [MaintenancePage].
  static Page<void> page() {
    return const MaterialPage<void>(
      child: MaintenancePage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      body: SafeArea(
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
                          label: l10n.maintenanceTitle,
                          child: ExcludeSemantics(
                            child: Icon(
                              Icons.build_circle_outlined,
                              size: 96,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxlg),
                        Text(
                          l10n.maintenanceTitle,
                          textAlign: TextAlign.center,
                          style: textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          l10n.maintenanceSubtitle,
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxlg),
                        AppButton.primary(
                          label: l10n.checkStatusButtonText,
                          leadingIcon: const Icon(
                            Icons.refresh_rounded,
                          ),
                          onPressed: () {
                            context.read<AppBloc>().add(
                                  const AppConfigLoaded(),
                                );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}