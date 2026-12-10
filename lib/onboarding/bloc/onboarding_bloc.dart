import 'dart:async';

import 'package:ads_consent_client/ads_consent_client.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc({
    required AdsConsentClient adsConsentClient,
  })  : 
        _adsConsentClient = adsConsentClient,
        super(const OnboardingInitial()) {
    on<EnableAdTrackingRequested>(
      _onEnableAdTrackingRequested,
      transformer: droppable(),
    );
  }

  final AdsConsentClient _adsConsentClient;

  Future<void> _onEnableAdTrackingRequested(
    EnableAdTrackingRequested event,
    Emitter<OnboardingState> emit,
  ) async {
    try {
      emit(const EnablingAdTracking());
      final adsConsentDetermined = await _adsConsentClient.requestConsent();
      emit(
        adsConsentDetermined
            ? const EnablingAdTrackingSucceeded()
            : const EnablingAdTrackingFailed(),
      );
    } catch (error, stackTrace) {
      emit(const EnablingAdTrackingFailed());
      addError(error, stackTrace);
    }
  }


}
