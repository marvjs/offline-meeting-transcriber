import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_config_repository/remote_config_repository.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';

/// {@template update_required_page}
/// Displayed when the installed application version is no longer supported.
///
/// The user must update the application before continuing.
/// {@endtemplate}
class UpdateRequiredPage extends StatelessWidget {
  /// {@macro update_required_page}
  const UpdateRequiredPage({
    super.key,
  });

  /// Creates the page used when an application update is required.
  static Page<void> page() {
    return const MaterialPage<void>(
      child: UpdateRequiredPage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final updateUrl =
        context.read<RemoteConfigRepository>().updateUrl;

    return UpdateRequiredView(
      updateUri: _parseUpdateUri(updateUrl),
    );
  }

  static Uri? _parseUpdateUri(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(value.trim());

    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return null;
    }

    if (uri.scheme != 'https' && uri.scheme != 'http') {
      return null;
    }

    return uri;
  }
}

/// Displays the update-required interface.
@visibleForTesting
class UpdateRequiredView extends StatefulWidget {
  /// Creates the update-required view.
  const UpdateRequiredView({
    required this.updateUri,
    super.key,
  });

  /// The external store or update page URI.
  ///
  /// When null, the update action is disabled.
  final Uri? updateUri;

  @override
  State<UpdateRequiredView> createState() =>
      _UpdateRequiredViewState();
}

class _UpdateRequiredViewState extends State<UpdateRequiredView> {
  bool _isOpeningUpdate = false;

  Future<void> _openUpdate() async {
    final updateUri = widget.updateUri;

    if (updateUri == null || _isOpeningUpdate) {
      return;
    }

    setState(() {
      _isOpeningUpdate = true;
    });

    try {
      final launched = await launchUrl(
        updateUri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        _showLaunchFailure();
      }
    } on Exception {
      if (mounted) {
        _showLaunchFailure();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningUpdate = false;
        });
      }
    }
  }

  void _showLaunchFailure() {
    final l10n = AppLocalizations.of(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.updateLaunchFailedMessage,
          ),
        ),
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
                      crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          image: true,
                          label: l10n.updateRequiredTitle,
                          child: ExcludeSemantics(
                            child: Icon(
                              Icons.system_update_outlined,
                              size: 96,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: AppSpacing.xxlg,
                        ),
                        Text(
                          l10n.updateRequiredTitle,
                          textAlign: TextAlign.center,
                          style:
                              textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(
                          height: AppSpacing.lg,
                        ),
                        Text(
                          l10n.updateRequiredSubtitle,
                          textAlign: TextAlign.center,
                          style:
                              textTheme.titleMedium?.copyWith(
                            color:
                                colorScheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(
                          height: AppSpacing.xxlg,
                        ),
                        AppButton.primary(
                          key: const Key(
                            'updateRequired_updateButton',
                          ),
                          label: l10n.updateButtonText,
                          leadingIcon: const Icon(
                            Icons.open_in_new_rounded,
                          ),
                          isLoading: _isOpeningUpdate,
                          onPressed: widget.updateUri == null
                              ? null
                              : _openUpdate,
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