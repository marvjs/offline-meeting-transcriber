import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'package:offline_meeting_transcriber/subscriptions/dialog/view/purchase_subscription_dialog.dart';

/// {@template nav_drawer_subscribe}
/// Displays a subscription call-to-action inside the navigation drawer.
/// {@endtemplate}
class NavDrawerSubscribe extends StatelessWidget {
  /// {@macro nav_drawer_subscribe}
  const NavDrawerSubscribe({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.lg),
      ),
      child: const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NavDrawerSubscribeTitle(),
            SizedBox(height: AppSpacing.xs),
            NavDrawerSubscribeSubtitle(),
            SizedBox(height: AppSpacing.xlg),
            NavDrawerSubscribeButton(),
          ],
        ),
      ),
    );
  }
}

/// Displays the subscription call-to-action title.
@visibleForTesting
class NavDrawerSubscribeTitle extends StatelessWidget {
  /// Creates the subscription title.
  const NavDrawerSubscribeTitle({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Text(
      l10n.navigationDrawerSubscribeTitle,
      textAlign: TextAlign.start,
      style: theme.textTheme.titleMedium?.copyWith(
        color: theme.colorScheme.onSecondaryContainer,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// Displays supporting information for the subscription call-to-action.
@visibleForTesting
class NavDrawerSubscribeSubtitle extends StatelessWidget {
  /// Creates the subscription subtitle.
  const NavDrawerSubscribeSubtitle({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Text(
      l10n.navigationDrawerSubscribeSubtitle,
      textAlign: TextAlign.start,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSecondaryContainer,
      ),
    );
  }
}

/// Opens the purchase subscription dialog.
@visibleForTesting
class NavDrawerSubscribeButton extends StatelessWidget {
  /// Creates the subscription action button.
  const NavDrawerSubscribeButton({
    super.key,
  });

  Future<void> _openPurchaseDialog(BuildContext context) async {
    final navigator = Navigator.of(context);
    final rootNavigator = Navigator.of(
      context,
      rootNavigator: true,
    );

    if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
      navigator.pop();

      await Future<void>.delayed(
        const Duration(milliseconds: 200),
      );
    }

    if (!context.mounted) {
      return;
    }

    await showPurchaseSubscriptionDialog(
      context: rootNavigator.context,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppButton.primary(
      label: l10n.navigationDrawerSubscribeButton,
      size: AppButtonSize.small,
      leadingIcon: const Icon(
        Icons.workspace_premium_outlined,
      ),
      onPressed: () => _openPurchaseDialog(context),
    );
  }
}