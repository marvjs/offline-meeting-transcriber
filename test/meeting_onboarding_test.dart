import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:offline_meeting_transcriber/meeting/meeting_onboarding.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('completion is persisted independently', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(meetingOnboardingKey), isNull);
    await completeMeetingOnboarding();
    expect(prefs.getBool(meetingOnboardingKey), isTrue);
  });

  testWidgets('three screens, back navigation and completion', (tester) async {
    var completed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MeetingOnboarding(
          onComplete: () async {
            await completeMeetingOnboarding();
            completed++;
          },
        ),
      ),
    );
    expect(find.text('Make every meeting count.'), findsOneWidget);
    final next = find.byKey(const Key('meeting-onboarding-next'));
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('From conversation to clarity.'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Make every meeting count.'), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('Keep the important things.'), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(completed, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('skip completes onboarding', (tester) async {
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: MeetingOnboarding(
          onComplete: () async {
            completed = true;
          },
        ),
      ),
    );
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(completed, isTrue);
  });
}
