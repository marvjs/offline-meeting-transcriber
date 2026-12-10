import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:offline_meeting_transcriber/meeting/model.dart';

void main() {
  test('quota uses local calendar and charges start day', () {
    final a = Allowance();
    final before = DateTime(2026, 12, 6, 23, 59), after = DateTime(2026, 12, 7);
    a.charge('seconds', 2000, before);
    expect(a.remaining('seconds', before), 0);
    expect(a.remaining('seconds', after), 1800);
    a.charge('record', 1, before);
    expect(a.remaining('record', before), 2);
    expect(a.remaining('record', after), 3);
  });
  test('meeting round trip and participant/transcript search', () {
    final m = Meeting(
      id: '1',
      title: 'Kickoff',
      people: 'Alex',
      language: 'en',
      created: '2026-12-06T12:00:00',
      segments: [
        Segment(speaker: 'Alex', text: 'Milestone', seconds: 30, kind: 1),
      ],
    );
    final restored = Meeting.fromJson(m.toJson());
    expect(restored.matches('MILESTONE'), true);
    expect(restored.matches('alex'), true);
    expect(restored.segments.single.kind, 1);
    expect(clock(3661), '01:01:01');
  });
  test('persist library and allowances across reopening', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final s = MeetingStore(prefs);
    s.meetings.add(
      Meeting(
        id: 'x',
        title: 'Review',
        people: '',
        language: 'fr',
        created: '2026-12-06T12:00:00',
      ),
    );
    s.allowance.charge('pdf', 1, DateTime(2026, 12, 6));
    await s.save();
    final restored = MeetingStore(prefs)..load();
    expect(restored.meetings.single.title, 'Review');
    expect(restored.allowance.remaining('pdf', DateTime(2026, 12, 6)), 1);
  });
}
