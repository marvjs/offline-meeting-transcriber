import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_meeting_transcriber/app/bloc/app_bloc.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'package:offline_meeting_transcriber/onboarding/bloc/onboarding_bloc.dart';
import 'package:offline_meeting_transcriber/onboarding/widgets/onboarding_view_item.dart';

/// {@template onboarding_view}
/// Displays the application's onboarding flow.
///
/// The first step introduces the application's privacy approach. The second
/// step allows the user to configure advertising consent.
/// {@endtemplate}
class OnboardingView extends StatefulWidget {
  /// {@macro onboarding_view}
  const OnboardingView({
    super.key,
  });

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  static const Duration _pageTransitionDuration = Duration(
    milliseconds: 400,
  );

  static const Curve _pageTransitionCurve = Curves.easeInOut;

  static const int _privacyPageIndex = 0;
  static const int _adsConsentPageIndex = 1;
  static const int _pageCount = 2;

  late final PageController _pageController;

  int _currentPageIndex = _privacyPageIndex;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(
      initialPage: _privacyPageIndex,
    );
  }

  Future<void> _goToPage(int pageIndex) async {
    if (!_pageController.hasClients) {
      return;
    }

    await _pageController.animateToPage(
      pageIndex,
      duration: _pageTransitionDuration,
      curve: _pageTransitionCurve,
    );
  }

  void _completeOnboarding() {
    context.read<AppBloc>().add(
          const AppOnboardingCompleted(),
        );
  }

  void _requestAdsConsent() {
    context.read<OnboardingBloc>().add(
          const EnableAdTrackingRequested(),
        );
  }

  void _onOnboardingStateChanged(
    BuildContext context,
    OnboardingState state,
  ) {
    if (state is EnablingAdTrackingSucceeded ||
        state is EnablingAdTrackingFailed) {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return BlocListener<OnboardingBloc, OnboardingState>(
      listener: _onOnboardingStateChanged,
      child: ColoredBox(
        color: colorScheme.surface,
        child: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xxlg,
                  AppSpacing.xxlg,
                  AppSpacing.xxlg,
                  0,
                ),
                child: Column(
                  children: [
                    _OnboardingTitle(),
                    SizedBox(height: AppSpacing.sm),
                    _OnboardingSubtitle(),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _OnboardingProgress(
                currentPageIndex: _currentPageIndex,
                pageCount: _pageCount,
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: PageView(
                  key: const Key('onboarding_pageView'),
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (pageIndex) {
                    setState(() {
                      _currentPageIndex = pageIndex;
                    });
                  },
                  children: [
                    OnboardingViewItem(
                      key: const Key('onboarding_pageOne'),
                      pageNumberTitle: l10n.onboardingStepOneNumber,
                      title: l10n.onboardingPrivacyTitle,
                      subtitle: l10n.onboardingPrivacySubtitle,
                      primaryButton: AppButton.primary(
                        key: const Key(
                          'onboardingItem_primaryButton_pageOne',
                        ),
                        label: l10n.onboardingContinueButton,
                        trailingIcon: const Icon(
                          Icons.arrow_forward_rounded,
                        ),
                        onPressed: () {
                          _goToPage(_adsConsentPageIndex);
                        },
                      ),
                      secondaryButton: const SizedBox.shrink(),
                    ),
                    OnboardingViewItem(
                      key: const Key('onboarding_pageTwo'),
                      pageNumberTitle: l10n.onboardingStepTwoNumber,
                      title: l10n.onboardingAdsTitle,
                      subtitle: l10n.onboardingAdsSubtitle,
                      primaryButton: AppButton.primary(
                        key: const Key(
                          'onboardingItem_primaryButton_pageTwo',
                        ),
                        label: l10n.onboardingAllowAdsButton,
                        leadingIcon: const Icon(
                          Icons.verified_user_outlined,
                        ),
                        onPressed: _requestAdsConsent,
                      ),
                      secondaryButton: AppButton.text(
                        key: const Key(
                          'onboardingItem_secondaryButton_pageTwo',
                        ),
                        label: l10n.onboardingDeclineAdsButton,
                        onPressed: _completeOnboarding,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

/// Displays the onboarding welcome title.
class _OnboardingTitle extends StatelessWidget {
  const _OnboardingTitle();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Text(
      l10n.onboardingWelcomeTitle,
      key: const Key('onboardingView_onboardingTitle'),
      textAlign: TextAlign.center,
      style: textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// Displays supporting text below the onboarding welcome title.
class _OnboardingSubtitle extends StatelessWidget {
  const _OnboardingSubtitle();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Text(
      l10n.onboardingSubtitle,
      key: const Key('onboardingView_onboardingSubtitle'),
      textAlign: TextAlign.center,
      style: theme.textTheme.titleMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Displays progress through the onboarding pages.
class _OnboardingProgress extends StatelessWidget {
  const _OnboardingProgress({
    required this.currentPageIndex,
    required this.pageCount,
  });

  final int currentPageIndex;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: '${currentPageIndex + 1} of $pageCount',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          pageCount,
          (index) {
            final isSelected = index == currentPageIndex;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              width: isSelected ? 24 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(100),
              ),
            );
          },
        ),
      ),
    );
  }
}