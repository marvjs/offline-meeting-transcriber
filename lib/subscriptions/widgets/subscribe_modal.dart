import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'package:offline_meeting_transcriber/subscriptions/dialog/view/purchase_subscription_dialog.dart';

/// {@template subscribe_modal}
/// Displays a subscription call-to-action.
///
/// The modal inherits its surface, typography, and action colors from the
/// application's active theme.
/// {@endtemplate}
class SubscribeModal extends StatelessWidget {
  /// {@macro subscribe_modal}
  const SubscribeModal({
    super.key,
  });

  /// Route name used when displaying this modal through named navigation.
  static const String name = '/subscribeModal';

  Future<void> _openPurchaseDialog(BuildContext context) async {
    await showPurchaseSubscriptionDialog(
      context: context,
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xlg,
          AppSpacing.lg,
          AppSpacing.xlg,
          AppSpacing.xlg,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 560,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.subscribeModalTitle,
                  style: textTheme.displaySmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(
                  height: AppSpacing.sm + AppSpacing.xxs,
                ),
                Text(
                  l10n.subscribeModalSubtitle,
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxlg),
                AppButton.primary(
                  key: const Key(
                    'subscribeModal_subscribeButton',
                  ),
                  label: l10n.subscribeButtonText,
                  leadingIcon: const Icon(
                    Icons.workspace_premium_outlined,
                  ),
                  onPressed: () {
                    _openPurchaseDialog(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}