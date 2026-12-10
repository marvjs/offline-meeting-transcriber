// test/src/models_test.dart
import 'package:fcm_hub_client/src/models.dart'; // Adjust path if needed
import 'package:test/test.dart';

void main() {
  group('NotificationResponse', () {
    test('fromJson parses correctly with all fields', () {
      final json = {
        'message': 'Successfully sent',
        'total_targets': 150,
      };

      final response = NotificationResponse.fromJson(json);

      expect(response.message, 'Successfully sent');
      expect(response.totalTargets, 150);
    });

    test('fromJson uses defaults when fields are missing', () {
      final response = NotificationResponse.fromJson({});

      expect(response.message, '');
      expect(response.totalTargets, 0);
    });
  });
}