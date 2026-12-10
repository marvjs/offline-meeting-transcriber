import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/meeting/speech_languages.dart';
import '../lib/meeting/strings.dart';

void main() {
  test('speech language codes are independent of UI locales', () {
    expect(speechLanguageCodes.length, 100);
    expect(meetingLocales.length, 5);
    for (final code in ['sw', 'ar', 'ja', 'hi', 'zh', 'auto']) {
      expect(normalizeSpeechLanguage(code), code);
    }
    expect(normalizeSpeechLanguage('unsupported'), 'auto');
    expect(meetingLocalization(const Locale('fr')).meetingSpeechSw, 'swahili');
  });
  testWidgets('search and select a language outside UI locales', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                selected = await chooseSpeechLanguage(context, 'auto');
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Swahili');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Swahili').last);
    await tester.pumpAndSettle();
    expect(selected, 'sw');
    expect(tester.takeException(), isNull);
  });
}
