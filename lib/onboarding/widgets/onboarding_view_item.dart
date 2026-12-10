import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

/// {@template onboarding_view_item}
/// Displays the content and actions for one onboarding step.
///
/// The item supports an optional illustration, optional secondary action,
/// large accessibility text, long localized content, and compact screens.
/// Its colors are derived from the active application theme.
/// {@endtemplate}
class OnboardingViewItem extends StatelessWidget {
  /// {@macro onboarding_view_item}
  const OnboardingViewItem({
    required this.pageNumberTitle,
    required this.title,
    required this.subtitle,
    required this.primaryButton,
    this.secondaryButton,
    this.illustration,
    super.key,
  });

  /// A short description of the current step.
  ///
  /// For example, "Step 1 of 2".
  final String pageNumberTitle;

  /// The primary heading for this onboarding step.
  final String title;

  /// Supporting information displayed below [title].
  final String subtitle;

  /// The main action for this onboarding step.
  final Widget primaryButton;

  /// An optional lower-emphasis action.
  final Widget? secondaryButton;

  /// An optional visual displayed between the step label and title.
  final Widget? illustration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - AppSpacing.lg,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 560,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppSpacing.lg),
                    border: Border.all(
                      color: colorScheme.outlineVariant,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xlg,
                      vertical: AppSpacing.xxlg,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            pageNumberTitle,
                            key: const Key(
                              'onboardingItem_pageNumberTitle',
                            ),
                            textAlign: TextAlign.center,
                            style: textTheme.labelLarge?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (illustration != null) ...[
                            const SizedBox(height: AppSpacing.xlg),
                            Center(
                              child: illustration,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xlg),
                          Text(
                            title,
                            key: const Key('onboardingItem_title'),
                            textAlign: TextAlign.center,
                            style: textTheme.headlineMedium?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            subtitle,
                            key: const Key('onboardingItem_subtitle'),
                            textAlign: TextAlign.center,
                            style: textTheme.titleMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: AppSpacing.xxlg),
                          primaryButton,
                          if (secondaryButton != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            secondaryButton!,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}