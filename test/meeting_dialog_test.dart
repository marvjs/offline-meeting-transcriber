import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/meeting/meeting_dialog.dart';

void main() {
  for (final save in [true, false]) {
    testWidgets('form controllers survive dialog dismissal (save=$save)', (
      tester,
    ) async {
      var finished = false;
      String? saved;
      final controller = TextEditingController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  final result = await showMeetingFormDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      content: TextFormField(controller: controller),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          child: const Text('Save'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  );
                  if (result == true) saved = controller.text;
                  controller.dispose();
                  finished = true;
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Meeting draft');
      await tester.tap(find.text(save ? 'Save' : 'Cancel'));
      await tester.pump();
      expect(finished, isFalse);
      expect(controller.text, 'Meeting draft');
      await tester.pumpAndSettle();
      expect(finished, isTrue);
      expect(saved, save ? 'Meeting draft' : null);
      expect(tester.takeException(), isNull);
    });
  }
}
