import 'package:app_ui/app_ui.dart'
    show AppButton,  AppSpacing;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_meeting_transcriber/ads/bloc/full_screen_ads_bloc.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'package:offline_meeting_transcriber/subscriptions/dialog/view/purchase_subscription_dialog.dart';

/// {@template subscribe_with_feature_limit_modal}
/// Displays the available options after a user reaches a feature limit.
///
/// The user can subscribe for unrestricted access or request a rewarded ad
/// when that alternative is available.
/// {@endtemplate}
@visibleForTesting
class SubscribeWithFeatureLimitModal extends StatelessWidget {
  /// {@macro subscribe_with_feature_limit_modal}
  const SubscribeWithFeatureLimitModal({
    super.key,
  });

  void _openPurchaseDialog(BuildContext context) {
    showPurchaseSubscriptionDialog(
      context: context,
    );
  }

  void _requestRewardedAd(BuildContext context) {
    context.read<FullScreenAdsBloc>().add(
          const ShowRewardedAdRequested(),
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
                Icon(
                  Icons.lock_clock_outlined,
                  size: 48,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.subscribeWithFeatureLimitModalTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(
                  height: AppSpacing.sm + AppSpacing.xxs,
                ),
                Text(
                  l10n.subscribeWithFeatureLimitModalSubtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxlg),
                AppButton.primary(
                  key: const Key(
                    'subscribeWithFeatureLimitModal_subscribeButton',
                  ),
                  label: l10n.subscribeButtonText,
                  leadingIcon: const Icon(
                    Icons.workspace_premium_outlined,
                  ),
                  onPressed: () {
                    _openPurchaseDialog(context);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton.outlined(
                  key: const Key(
                    'subscribeWithFeatureLimitModal_watchVideoButton',
                  ),
                  label:
                      l10n.subscribeWithFeatureLimitModalWatchVideoButton,
                  leadingIcon: const Icon(
                    Icons.play_circle_outline_rounded,
                  ),
                  onPressed: () {
                    _requestRewardedAd(context);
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