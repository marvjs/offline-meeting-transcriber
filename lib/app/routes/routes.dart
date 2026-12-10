import 'package:offline_meeting_transcriber/app/bloc/app_bloc.dart';
import 'package:offline_meeting_transcriber/home/view/home_page.dart';
import 'package:offline_meeting_transcriber/maintenance/view/maintenance_page.dart';
import 'package:offline_meeting_transcriber/onboarding/view/onboarding_page.dart';
import 'package:flutter/widgets.dart';
import 'package:offline_meeting_transcriber/update/view/update_required_page.dart';

List<Page<dynamic>> onGenerateAppViewPages(
  AppStatus state,
  List<Page<dynamic>> pages,
) {
  switch (state) {
    case AppStatus.onboardingRequired:
      return [OnboardingPage.page()];
    case AppStatus.maintenance:
      return [MaintenancePage.page()];
    case AppStatus.updateRequired:
      return [UpdateRequiredPage.page()];
    case AppStatus.unauthenticated:
    case AppStatus.authenticated:
      return [HomePage.page()];
  }
}
