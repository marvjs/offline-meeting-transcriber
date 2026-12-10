import 'package:ads_consent_client/ads_consent_client.dart';
import 'package:flutter/material.dart' hide ProgressIndicator;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_meeting_transcriber/onboarding/bloc/onboarding_bloc.dart';
import 'package:offline_meeting_transcriber/onboarding/view/onboarding_view.dart';

/// {@template onboarding_page}
/// Creates and provides the onboarding flow.
///
/// This page provides [OnboardingBloc] to [OnboardingView] and inherits its
/// surface color from the application's active theme.
/// {@endtemplate}
class OnboardingPage extends StatelessWidget {
  /// {@macro onboarding_page}
  const OnboardingPage({
    super.key,
  });

  /// Creates the page used to display the onboarding flow.
  static Page<void> page() {
    return const MaterialPage<void>(
      child: OnboardingPage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return OnboardingBloc(
          adsConsentClient: context.read<AdsConsentClient>(),
        );
      },
      child: const Scaffold(
        body: OnboardingView(),
      ),
    );
  }
}