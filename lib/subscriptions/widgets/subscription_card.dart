import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:purchase_repository/purchase_repository.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'package:offline_meeting_transcriber/subscriptions/dialog/bloc/subscriptions_bloc.dart';

/// {@template subscription_card}
/// Displays a purchasable subscription plan.
///
/// The card shows the plan name and price while collapsed. Expanding the card
/// reveals the subscription benefits and purchase action.
/// {@endtemplate}
class SubscriptionCard extends StatefulWidget {
  /// {@macro subscription_card}
  const SubscriptionCard({
    required this.subscription,
    this.isExpanded = false,
    this.isBestValue = false,
    super.key,
  });

  /// The subscription represented by this card.
  final Subscription subscription;

  /// Whether the card should initially display its details.
  final bool isExpanded;

  /// Whether this subscription should be presented as the best-value option.
  final bool isBestValue;

  @override
  State<SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends State<SubscriptionCard> {
  static const Duration _expansionDuration = Duration(
    milliseconds: 300,
  );

  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isExpanded;
  }

  @override
  void didUpdateWidget(covariant SubscriptionCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isExpanded != widget.isExpanded) {
      _isExpanded = widget.isExpanded;
    }
  }

  String _formatPrice({
    required BuildContext context,
    required int amountInMinorUnits,
  }) {
    final locale = Localizations.localeOf(context).toLanguageTag();

    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: r'$',
    );

    return formatter.format(amountInMinorUnits / 100);
  }

  String _buildPriceText(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final subscription = widget.subscription;

    if (subscription.type == ProductType.lifetime) {
      final price = subscription.price.oneTime ?? 0;
      final formattedPrice = _formatPrice(
        context: context,
        amountInMinorUnits: price,
      );

      return '$formattedPrice ${l10n.subscriptionLifetimeLabel}';
    }

    final monthlyPrice = subscription.price.monthly ?? 0;
    final annualPrice = subscription.price.annual ?? 0;

    final formattedMonthlyPrice = _formatPrice(
      context: context,
      amountInMinorUnits: monthlyPrice,
    );

    final formattedAnnualPrice = _formatPrice(
      context: context,
      amountInMinorUnits: annualPrice,
    );

    return '$formattedMonthlyPrice/${l10n.monthAbbreviation} · '
        '$formattedAnnualPrice/${l10n.yearAbbreviation}';
  }

  void _expand() {
    if (_isExpanded) {
      return;
    }

    setState(() {
      _isExpanded = true;
    });
  }

  void _collapse() {
    if (!_isExpanded) {
      return;
    }

    setState(() {
      _isExpanded = false;
    });
  }

  void _purchase() {
    context.read<SubscriptionsBloc>().add(
          SubscriptionPurchaseRequested(
            subscription: widget.subscription,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final priceText = _buildPriceText(
      context,
      l10n,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: AnimatedSize(
        duration: _expansionDuration,
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xlg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SubscriptionCardHeader(
                subscription: widget.subscription,
                priceText: priceText,
                isBestValue: widget.isBestValue,
              ),
              AnimatedSwitcher(
                duration: _expansionDuration,
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: _isExpanded
                    ? _SubscriptionCardDetails(
                        key: const ValueKey(
                          'subscriptionCard_expanded',
                        ),
                        subscription: widget.subscription,
                        onPurchase: _purchase,
                        onCollapse: _collapse,
                      )
                    : Padding(
                        key: const ValueKey(
                          'subscriptionCard_collapsed',
                        ),
                        padding: const EdgeInsets.only(
                          top: AppSpacing.xlg,
                        ),
                        child: AppButton.outlined(
                          key: const Key(
                            'subscriptionCard_viewDetails_appButton',
                          ),
                          label: l10n.subscriptionViewDetailsButton,
                          size: AppButtonSize.small,
                          trailingIcon: const Icon(
                            Icons.expand_more_rounded,
                          ),
                          onPressed: _expand,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Displays the plan name, price, and optional best-value indicator.
class _SubscriptionCardHeader extends StatelessWidget {
  const _SubscriptionCardHeader({
    required this.subscription,
    required this.priceText,
    required this.isBestValue,
  });

  final Subscription subscription;
  final String priceText;
  final bool isBestValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subscription.plan.name,
          style: textTheme.titleLarge?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          priceText,
          style: textTheme.headlineSmall?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (isBestValue) ...[
          const SizedBox(height: AppSpacing.md),
          const _BestValueBadge(),
        ],
      ],
    );
  }
}

/// Displays a theme-aware best-value badge.
class _BestValueBadge extends StatelessWidget {
  const _BestValueBadge();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Assets.icons.bestValue.svg(
      key: const Key('subscriptionCard_bestValueSvg'),
      colorFilter: ColorFilter.mode(
        colorScheme.tertiary,
        BlendMode.srcIn,
      ),
    );
  }
}

/// Displays the expanded benefits and purchase controls.
class _SubscriptionCardDetails extends StatelessWidget {
  const _SubscriptionCardDetails({
    required this.subscription,
    required this.onPurchase,
    required this.onCollapse,
    super.key,
  });

  final Subscription subscription;
  final VoidCallback onPurchase;
  final VoidCallback onCollapse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xlg),
        const Divider(
          indent: 0,
          endIndent: 0,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.subscriptionPurchaseBenefits,
          style: textTheme.titleSmall?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final benefit in subscription.benefits)
          _SubscriptionBenefit(
            key: ValueKey(benefit),
            benefit: benefit,
          ),
        const SizedBox(height: AppSpacing.md),
        const Divider(
          indent: 0,
          endIndent: 0,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton.primary(
          key: const Key(
            'subscriptionCard_subscribe_appButton',
          ),
          label: l10n.subscriptionPurchaseButton,
          size: AppButtonSize.small,
          leadingIcon: const Icon(
            Icons.workspace_premium_outlined,
          ),
          onPressed: onPurchase,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton.text(
          key: const Key(
            'subscriptionCard_hideDetails_appButton',
          ),
          label: l10n.subscriptionHideDetailsButton,
          size: AppButtonSize.small,
          trailingIcon: const Icon(
            Icons.expand_less_rounded,
          ),
          onPressed: onCollapse,
        ),
      ],
    );
  }
}

/// Displays one benefit included with a subscription.
class _SubscriptionBenefit extends StatelessWidget {
  const _SubscriptionBenefit({
    required this.benefit,
    super.key,
  });

  final String benefit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 20,
            color: colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              benefit,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}