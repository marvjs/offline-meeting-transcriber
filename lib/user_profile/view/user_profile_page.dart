import 'dart:convert';

import 'package:app_ui/app_ui.dart'
    show AppBackButton, AppSpacing, AppSwitch, Assets;
import 'package:data_backup_repository/data_backup_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:user_repository/user_repository.dart';
import 'package:offline_meeting_transcriber/app/app.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'package:offline_meeting_transcriber/subscriptions/subscriptions.dart';
import 'package:offline_meeting_transcriber/terms_of_service/terms_of_service.dart';
import 'package:offline_meeting_transcriber/theme_selector/view/theme_selector.dart';
import 'package:offline_meeting_transcriber/user_profile/user_profile.dart';

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  static MaterialPageRoute<void> route() {
    return MaterialPageRoute<void>(
      builder: (_) => const UserProfilePage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<UserProfileBloc>(
      create: (_) => UserProfileBloc(
        userRepository: context.read<UserRepository>(),
        notificationsRepository:
            context.read<NotificationsRepository>(),
        dataBackupRepository:
            context.read<DataBackupRepository>(),
      )..add(const FetchNotificationsEnabled()),
      child: const UserProfileView(),
    );
  }
}

@visibleForTesting
class UserProfileView extends StatefulWidget {
  const UserProfileView({super.key});

  @override
  State<UserProfileView> createState() {
    return _UserProfileViewState();
  }
}

class _UserProfileViewState extends State<UserProfileView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(
    AppLifecycleState lifecycleState,
  ) {
    if (lifecycleState == AppLifecycleState.resumed) {
      context.read<UserProfileBloc>().add(
        const FetchNotificationsEnabled(),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUserSubscribed = context.select<AppBloc, bool>(
      (bloc) => bloc.state.isUserSubscribed,
    );

    final notificationsEnabled =
        context.select<UserProfileBloc, bool>(
      (bloc) => bloc.state.notificationsEnabled,
    );

    final dataManagementState = context.select<
        UserProfileBloc,
        ({
          bool inProgress,
          bool backupInProgress,
          bool restoreInProgress,
        })>(
      (bloc) => (
        inProgress: bloc.state.dataManagementInProgress,
        backupInProgress: bloc.state.backupInProgress,
        restoreInProgress: bloc.state.restoreInProgress,
      ),
    );

    final l10n = AppLocalizations.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<UserProfileBloc, UserProfileState>(
          listenWhen: (previous, current) {
            return previous.status != current.status;
          },
          listener: (context, state) {
            _handleUserProfileState(
              context: context,
              state: state,
              l10n: l10n,
            );
          },
        ),
        BlocListener<AppBloc, AppState>(
          listenWhen: (previous, current) {
            return previous.status != current.status;
          },
          listener: (context, state) {
            if (state.status == AppStatus.unauthenticated) {
              Navigator.of(context).maybePop();
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
        ),
        body: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const UserProfileTitle(),
                  const SizedBox(height: AppSpacing.lg),
                  const _UserProfileDivider(),

                  UserProfileSubtitle(
                    subtitle:
                        l10n.userProfileSubscriptionDetailsSubtitle,
                  ),

                  if (isUserSubscribed)
                    UserProfileItem(
                      key: const Key(
                        'userProfilePage_subscriptionItem',
                      ),
                      title: l10n.manageSubscriptionTile,
                      trailing: const Icon(
                        Icons.chevron_right,
                      ),
                      onTap: () {
                        Navigator.of(context).push<void>(
                          ManageSubscriptionPage.route(),
                        );
                      },
                    )
                  else
                    UserProfileSubscribeBox(
                      onSubscribePressed: () {
                        showPurchaseSubscriptionDialog(
                          context: context,
                        );
                      },
                    ),

                  const _UserProfileDivider(),

                  UserProfileSubtitle(
                    subtitle: l10n.userProfileSettingsSubtitle,
                  ),

                  UserProfileItem(
                    key: const Key(
                      'userProfilePage_themeItem',
                    ),
                    leading: const Icon(
                      Icons.palette_outlined,
                    ),
                    title: l10n.theme,
                    trailing: const ThemeSelector(),
                  ),

                  UserProfileItem(
                    key: const Key(
                      'userProfilePage_supportItem',
                    ),
                    leading: const Icon(
                      Icons.support_agent_outlined,
                    ),
                    title: l10n.contactSupport,
                    onTap: () {
                      context.read<UserProfileBloc>().add(
                            const UserProfileContactSupportRequested(),
                          );
                    },
                  ),

                  UserProfileItem(
                    key: const Key(
                      'userProfilePage_notificationsItem',
                    ),
                    leading:
                        Assets.icons.notificationsIcon.svg(),
                    title: l10n
                        .userProfileSettingsNotificationsTitle,
                    trailing: AppSwitch(
                      onText: l10n.checkboxOnTitle,
                      offText:
                          l10n.userProfileCheckboxOffTitle,
                      value: notificationsEnabled,
                      onChanged: (_) {
                        context.read<UserProfileBloc>().add(
                              const ToggleNotifications(),
                            );
                      },
                    ),
                  ),

                  const _UserProfileDivider(),

                  UserProfileSubtitle(
                    subtitle: l10n.dataManagementSubtitle,
                  ),

                  UserProfileItem(
                    key: const Key(
                      'userProfilePage_backupItem',
                    ),
                    leading:
                        dataManagementState.backupInProgress
                            ? const _UserProfileOperationProgressIndicator()
                            : const Icon(
                                Icons.cloud_download_outlined,
                              ),
                    title:
                        dataManagementState.backupInProgress
                            ? l10n
                                .userProfileBackupInProgressTitle
                            : l10n.backupDataTitle,
                    enabled: !dataManagementState.inProgress,
                    onTap: () {
                      _requestBackup(
                        context: context,
                        l10n: l10n,
                      );
                    },
                  ),

                  UserProfileItem(
                    key: const Key(
                      'userProfilePage_restoreItem',
                    ),
                    leading:
                        dataManagementState.restoreInProgress
                            ? const _UserProfileOperationProgressIndicator()
                            : const Icon(
                                Icons.cloud_upload_outlined,
                              ),
                    title:
                        dataManagementState.restoreInProgress
                            ? l10n
                                .userProfileRestoreInProgressTitle
                            : l10n.restoreDataTitle,
                    enabled: !dataManagementState.inProgress,
                    onTap: () {
                      _requestRestore(
                        context: context,
                        l10n: l10n,
                      );
                    },
                  ),

                  const _UserProfileDivider(),

                  UserProfileSubtitle(
                    subtitle: l10n.userProfileLegalSubtitle,
                  ),

                  UserProfileItem(
                    key: const Key(
                      'userProfilePage_termsOfServiceItem',
                    ),
                    leading: Assets.icons.termsOfUseIcon.svg(
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).iconTheme.color!,
                        BlendMode.srcIn,
                      ),
                    ),
                    title: l10n
                        .userProfileLegalTermsOfUseAndPrivacyPolicyTitle,
                    onTap: () {
                      Navigator.of(context).push<void>(
                        TermsOfServicePage.route(),
                      );
                    },
                  ),

                  UserProfileItem(
                    key: const Key(
                      'userProfilePage_aboutItem',
                    ),
                    leading: Assets.icons.aboutIcon.svg(
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).iconTheme.color!,
                        BlendMode.srcIn,
                      ),
                    ),
                    title:
                        l10n.userProfileLegalAboutTitle,
                  ),

                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _requestBackup({
    required BuildContext context,
    required AppLocalizations l10n,
  }) async {
    final passphrase = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return _BackupPassphraseDialog(
          mode: _BackupPassphraseDialogMode.export,
          l10n: l10n,
        );
      },
    );

    if (!context.mounted || passphrase == null) {
      return;
    }

    context.read<UserProfileBloc>().add(
          UserProfileBackupRequested(
            passphrase: passphrase,
          ),
        );
  }

  Future<void> _requestRestore({
    required BuildContext context,
    required AppLocalizations l10n,
  }) async {
    final shouldContinue = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return _RestoreWarningDialog(
          l10n: l10n,
        );
      },
    );

    if (!context.mounted || shouldContinue != true) {
      return;
    }

    final passphrase = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return _BackupPassphraseDialog(
          mode: _BackupPassphraseDialogMode.restore,
          l10n: l10n,
        );
      },
    );

    if (!context.mounted || passphrase == null) {
      return;
    }

    context.read<UserProfileBloc>().add(
          UserProfileRestoreRequested(
            passphrase: passphrase,
          ),
        );
  }

  void _handleUserProfileState({
    required BuildContext context,
    required UserProfileState state,
    required AppLocalizations l10n,
  }) {
    final messenger = ScaffoldMessenger.of(context);

    switch (state.status) {
      case UserProfileStatus.backupSucceeded:
        final result = state.backupResult;

        _showSnackBar(
          messenger: messenger,
          message: result == null
              ? l10n.userProfileBackupSucceededSnackbar
              : l10n
                  .userProfileBackupSucceededDetailsSnackbar(
                  result.recordCount,
                ),
        );

      case UserProfileStatus.backupDismissed:
        _showSnackBar(
          messenger: messenger,
          message:
              l10n.userProfileBackupDismissedSnackbar,
        );

      case UserProfileStatus.backupUnavailable:
        _showSnackBar(
          messenger: messenger,
          message:
              l10n.userProfileBackupUnavailableSnackbar,
        );

      case UserProfileStatus.backupFailed:
        _showSnackBar(
          messenger: messenger,
          message: l10n.userProfileBackupFailedSnackbar,
        );

      case UserProfileStatus.restoreSucceeded:
        final result = state.restoreResult;

        _showSnackBar(
          messenger: messenger,
          message: result == null
              ? l10n.userProfileRestoreSucceededSnackbar
              : l10n
                  .userProfileRestoreSucceededDetailsSnackbar(
                  result.insertedRecordCount,
                  result.updatedRecordCount,
                ),
        );

      case UserProfileStatus.restoreCancelled:
        _showSnackBar(
          messenger: messenger,
          message:
              l10n.userProfileRestoreCancelledSnackbar,
        );

      case UserProfileStatus.restoreFailed:
        _showSnackBar(
          messenger: messenger,
          message: l10n.userProfileRestoreFailedSnackbar,
        );

      case UserProfileStatus.initial:
      case UserProfileStatus.fetchingNotificationsEnabled:
      case UserProfileStatus
            .fetchingNotificationsEnabledFailed:
      case UserProfileStatus
            .fetchingNotificationsEnabledSucceeded:
      case UserProfileStatus.togglingNotifications:
      case UserProfileStatus.togglingNotificationsFailed:
      case UserProfileStatus
            .togglingNotificationsSucceeded:
      case UserProfileStatus.userUpdated:
      case UserProfileStatus.backupInProgress:
      case UserProfileStatus.restoreInProgress:
        break;
    }
  }

  void _showSnackBar({
    required ScaffoldMessengerState messenger,
    required String message,
  }) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }
}

@visibleForTesting
class UserProfileTitle extends StatelessWidget {
  const UserProfileTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Text(
        l10n.userProfileTitle,
        style: theme.textTheme.displaySmall,
      ),
    );
  }
}

@visibleForTesting
class UserProfileSubtitle extends StatelessWidget {
  const UserProfileSubtitle({
    required this.subtitle,
    super.key,
  });

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Text(
        subtitle,
        style: theme.textTheme.titleSmall,
      ),
    );
  }
}

@visibleForTesting
class UserProfileItem extends StatelessWidget {
  const UserProfileItem({
    required this.title,
    this.leading,
    this.trailing,
    this.onTap,
    this.enabled = true,
    super.key,
  });

  static const _leadingWidth =
      AppSpacing.xxxlg + AppSpacing.sm;

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final hasLeading = leading != null;
    final theme = Theme.of(context);

    return ListTile(
      dense: true,
      enabled: enabled,
      leading: SizedBox(
        width: hasLeading ? _leadingWidth : 0,
        child: leading,
      ),
      trailing: trailing,
      visualDensity: const VisualDensity(
        vertical: VisualDensity.minimumDensity,
      ),
      contentPadding: EdgeInsets.fromLTRB(
        hasLeading ? 0 : AppSpacing.xlg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      horizontalTitleGap: 0,
      minLeadingWidth:
          hasLeading ? _leadingWidth : 0,
      onTap: enabled ? onTap : null,
      title: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: enabled ? null : theme.disabledColor,
        ),
      ),
    );
  }
}

class _UserProfileOperationProgressIndicator
    extends StatelessWidget {
  const _UserProfileOperationProgressIndicator();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
        ),
      ),
    );
  }
}

class _RestoreWarningDialog extends StatelessWidget {
  const _RestoreWarningDialog({
    required this.l10n,
  });

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(
        Icons.restore_outlined,
      ),
      title: Text(
        l10n.userProfileRestoreWarningTitle,
      ),
      content: Text(
        l10n.userProfileRestoreWarningDescription,
      ),
      actions: <Widget>[
        TextButton(
          key: const Key(
            'restoreWarningDialog_cancelButton',
          ),
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: Text(
            l10n.userProfileDataManagementCancelButton,
          ),
        ),
        FilledButton(
          key: const Key(
            'restoreWarningDialog_continueButton',
          ),
          onPressed: () {
            Navigator.of(context).pop(true);
          },
          child: Text(
            l10n.userProfileDataManagementContinueButton,
          ),
        ),
      ],
    );
  }
}

enum _BackupPassphraseDialogMode {
  export,
  restore,
}

class _BackupPassphraseDialog extends StatefulWidget {
  const _BackupPassphraseDialog({
    required this.mode,
    required this.l10n,
  });

  final _BackupPassphraseDialogMode mode;
  final AppLocalizations l10n;

  @override
  State<_BackupPassphraseDialog> createState() {
    return _BackupPassphraseDialogState();
  }
}

class _BackupPassphraseDialogState
    extends State<_BackupPassphraseDialog> {
  final _formKey = GlobalKey<FormState>();

  final _passphraseController =
      TextEditingController();

  final _confirmationController =
      TextEditingController();

  bool _obscurePassphrase = true;
  bool _obscureConfirmation = true;

  bool get _isExport {
    return widget.mode ==
        _BackupPassphraseDialogMode.export;
  }

  @override
  void dispose() {
    _passphraseController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return AlertDialog(
      icon: Icon(
        _isExport
            ? Icons.lock_outline
            : Icons.lock_open_outlined,
      ),
      title: Text(
        _isExport
            ? l10n.userProfileCreateBackupPassphraseTitle
            : l10n.userProfileEnterBackupPassphraseTitle,
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 420,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  _isExport
                      ? l10n
                          .userProfileCreateBackupPassphraseDescription
                      : l10n
                          .userProfileEnterBackupPassphraseDescription,
                ),
                const SizedBox(
                  height: AppSpacing.lg,
                ),
                TextFormField(
                  key: const Key(
                    'backupPassphraseDialog_passphraseField',
                  ),
                  controller: _passphraseController,
                  obscureText: _obscurePassphrase,
                  autofocus: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: _isExport
                      ? TextInputAction.next
                      : TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: l10n
                        .userProfileBackupPassphraseLabel,
                    helperText: l10n
                        .userProfileBackupPassphraseHelper,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      key: const Key(
                        'backupPassphraseDialog_passphraseVisibilityButton',
                      ),
                      tooltip: _obscurePassphrase
                          ? l10n
                              .userProfileShowPassphraseTooltip
                          : l10n
                              .userProfileHidePassphraseTooltip,
                      onPressed: () {
                        setState(() {
                          _obscurePassphrase =
                              !_obscurePassphrase;
                        });
                      },
                      icon: Icon(
                        _obscurePassphrase
                            ? Icons.visibility_outlined
                            : Icons
                                .visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: _validatePassphrase,
                  onFieldSubmitted: (_) {
                    if (!_isExport) {
                      _submit();
                    }
                  },
                ),
                if (_isExport) ...<Widget>[
                  const SizedBox(
                    height: AppSpacing.lg,
                  ),
                  TextFormField(
                    key: const Key(
                      'backupPassphraseDialog_confirmationField',
                    ),
                    controller:
                        _confirmationController,
                    obscureText:
                        _obscureConfirmation,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction:
                        TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: l10n
                          .userProfileConfirmBackupPassphraseLabel,
                      border:
                          const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        key: const Key(
                          'backupPassphraseDialog_confirmationVisibilityButton',
                        ),
                        tooltip: _obscureConfirmation
                            ? l10n
                                .userProfileShowPassphraseTooltip
                            : l10n
                                .userProfileHidePassphraseTooltip,
                        onPressed: () {
                          setState(() {
                            _obscureConfirmation =
                                !_obscureConfirmation;
                          });
                        },
                        icon: Icon(
                          _obscureConfirmation
                              ? Icons
                                  .visibility_outlined
                              : Icons
                                  .visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: _validateConfirmation,
                    onFieldSubmitted: (_) {
                      _submit();
                    },
                  ),
                ],
                const SizedBox(
                  height: AppSpacing.md,
                ),
                Text(
                  l10n.userProfileBackupPassphraseWarning,
                  style:
                      Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: const Key(
            'backupPassphraseDialog_cancelButton',
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(
            l10n.userProfileDataManagementCancelButton,
          ),
        ),
        FilledButton(
          key: const Key(
            'backupPassphraseDialog_submitButton',
          ),
          onPressed: _submit,
          child: Text(
            _isExport
                ? l10n.userProfileCreateBackupButton
                : l10n.userProfileRestoreBackupButton,
          ),
        ),
      ],
    );
  }

  String? _validatePassphrase(String? value) {
    final passphrase = value ?? '';

    if (passphrase.trim().isEmpty) {
      return widget
          .l10n.userProfileBackupPassphraseRequired;
    }

    final byteLength = utf8.encode(passphrase).length;

    if (byteLength < 8) {
      return widget
          .l10n.userProfileBackupPassphraseTooShort;
    }

    if (byteLength > 1024) {
      return widget
          .l10n.userProfileBackupPassphraseTooLong;
    }

    return null;
  }

  String? _validateConfirmation(String? value) {
    final confirmation = value ?? '';

    if (confirmation.isEmpty) {
      return widget.l10n
          .userProfileBackupPassphraseConfirmationRequired;
    }

    if (confirmation !=
        _passphraseController.text) {
      return widget.l10n
          .userProfileBackupPassphrasesDoNotMatch;
    }

    return null;
  }

  void _submit() {
    final isValid =
        _formKey.currentState?.validate() ?? false;

    if (!isValid) {
      return;
    }

    Navigator.of(context).pop(
      _passphraseController.text,
    );
  }
}

class _UserProfileDivider extends StatelessWidget {
  const _UserProfileDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
      ),
      child: Divider(
        indent: 0,
        endIndent: 0,
      ),
    );
  }
}