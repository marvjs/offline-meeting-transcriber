import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Segment {
  Segment({this.seconds = 0, this.speaker = '', this.text = '', this.kind = 0});
  int seconds;
  String speaker, text;
  int kind; // 0 transcript, 1 decision, 2 action
  factory Segment.fromJson(Map<String, dynamic> j) => Segment(
    seconds: j['seconds'] as int,
    speaker: j['speaker'] as String,
    text: j['text'] as String,
    kind: j['kind'] as int,
  );
  Map<String, dynamic> toJson() => {
    'seconds': seconds,
    'speaker': speaker,
    'text': text,
    'kind': kind,
  };
}

class Meeting {
  Meeting({
    required this.id,
    required this.title,
    required this.people,
    required this.language,
    required this.created,
    this.seconds = 0,
    this.audio = false,
    this.complete = false,
    this.consent = false,
    List<Segment>? segments,
  }) : segments = segments ?? [];
  final String id, created;
  String title, people, language;
  int seconds;
  bool audio, complete, consent;
  List<Segment> segments;
  factory Meeting.fromJson(Map<String, dynamic> j) => Meeting(
    id: j['id'] as String,
    title: j['title'] as String,
    people: j['people'] as String,
    language: j['language'] as String,
    created: j['created'] as String,
    seconds: j['seconds'] as int,
    audio: j['audio'] as bool,
    complete: j['complete'] as bool,
    consent: j['consent'] as bool,
    segments: (j['segments'] as List)
        .map((e) => Segment.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'people': people,
    'language': language,
    'created': created,
    'seconds': seconds,
    'audio': audio,
    'complete': complete,
    'consent': consent,
    'segments': segments.map((s) => s.toJson()).toList(),
  };
  bool matches(String query) => [
    title,
    people,
    ...segments.expand((s) => [s.speaker, s.text]),
  ].any((s) => s.toLowerCase().contains(query.toLowerCase()));
}

String clock(int seconds) =>
    '${(seconds ~/ 3600).toString().padLeft(2, '0')}:${(seconds ~/ 60 % 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
String dayKey(DateTime now) => '${now.year}-${now.month}-${now.day}';

class Allowance {
  static const caps = {'record': 3, 'seconds': 1800, 'pdf': 2};
  final Map<String, Map<String, int>> days;
  Allowance([Map<String, Map<String, int>>? days]) : days = days ?? {};
  int used(String name, DateTime now) => days[dayKey(now)]?[name] ?? 0;
  int remaining(String name, DateTime now) =>
      (caps[name]! - used(name, now)).clamp(0, caps[name]!).toInt();
  void charge(String name, int n, DateTime started) {
    final d = days.putIfAbsent(dayKey(started), () => {});
    d[name] = (d[name] ?? 0) + n;
  }

  factory Allowance.fromJson(Map<String, dynamic> json) => Allowance(
    json.map((k, v) => MapEntry(k, Map<String, int>.from(v as Map))),
  );
}

class MeetingStore {
  MeetingStore(this.prefs);
  final SharedPreferences prefs;
  List<Meeting> meetings = [];
  Allowance allowance = Allowance();
  static const key = 'meeting_transcriber_v1';
  void load() {
    final raw = prefs.getString(key);
    if (raw == null) return;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    meetings = (j['meetings'] as List)
        .map((e) => Meeting.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    allowance = Allowance.fromJson(Map<String, dynamic>.from(j['days'] as Map));
  }

  Future<void> save() async {
    final ok = await prefs.setString(
      key,
      jsonEncode({
        'meetings': meetings.map((m) => m.toJson()).toList(),
        'days': allowance.days,
      }),
    );
    if (!ok) throw StateError('Local storage write failed');
  }
}
