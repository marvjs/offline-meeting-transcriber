import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';

class ManageSubscriptionPage extends StatelessWidget {
  const ManageSubscriptionPage({
    super.key,
  });

  static MaterialPageRoute<void> route() {
    return MaterialPageRoute<void>(
      builder: (_) => const ManageSubscriptionPage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const ManageSubscriptionView();
  }
}

@visibleForTesting
class ManageSubscriptionView extends StatelessWidget {
  const ManageSubscriptionView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.manageSubscriptionTile,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.manageSubscriptionBodyText,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              ListTile(
                key: const Key(
                  'manageSubscription_subscriptions',
                ),
                dense: true,
                horizontalTitleGap: AppSpacing.sm,
                leading: Icon(
                  Icons.open_in_new,
                  color: colorScheme.primary,
                ),
                title: Text(
                  l10n.manageSubscriptionLinkText,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                onTap: () {
                  // No possibility to revoke subscriptions from the app.
                  // Navigate the user to "Manage Subscriptions" page instead.
                  Navigator.maybePop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}