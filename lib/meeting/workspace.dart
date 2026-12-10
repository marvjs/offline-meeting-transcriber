import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:aes_encryption_client/aes_encryption_client.dart';
import 'package:encryption_client/encryption_client.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ads_consent_client/ads_consent_client.dart';
import 'package:purchase_repository/purchase_repository.dart';
import 'package:user_repository/user_repository.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as rc;
import 'package:offline_meeting_transcriber/app/app.dart';
import 'package:offline_meeting_transcriber/theme_selector/bloc/theme_mode_bloc.dart';
import 'package:offline_meeting_transcriber/subscriptions/dialog/bloc/subscriptions_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'audio.dart';
import 'meeting_onboarding.dart';
import 'meeting_dialog.dart';
import 'mobile_preview.dart';
import 'model.dart';
import 'strings.dart';
import 'speech_languages.dart';

class MeetingWorkspace extends StatefulWidget {
  const MeetingWorkspace({super.key});
  @override
  State<MeetingWorkspace> createState() => _MeetingWorkspaceState();
}

class _MeetingWorkspaceState extends State<MeetingWorkspace>
    with WidgetsBindingObserver {
  final _audio = MeetingAudio();
  final _search = TextEditingController();
  MeetingStore? _store;
  bool _showOnboarding = false;
  Future<void> _finishOnboarding() async {
    await completeMeetingOnboarding();
    if (mounted) setState(() => _showOnboarding = false);
  }

  Meeting? _meeting;
  String _screen = 'library';
  int _filter = 0;
  bool _busy = false,
      _loadFailed = false,
      _recording = false,
      _paused = false,
      _discard = false,
      _adEligible = false,
      _adAllowed = false,
      _playing = false;
  double? _progress;
  String _busyLabel = 'processing';
  Timer? _timer;
  final _watch = Stopwatch();
  final _levels = List<double>.filled(42, 0.04, growable: true);
  DateTime? _recordStarted;
  bool _recordFree = false;
  final _sections = [true, true, true];
  String t(String key) => meetingText(context, key);
  bool get _pro => context.read<AppBloc>().state.isUserSubscribed;
  bool get _nativeMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  bool get _mobile => _nativeMobile || meetingMobilePreview;
  bool _previewBannerEnabled = true;
  MeetingStore get store => _store!;
  int remaining(String key) => store.allowance.remaining(key, DateTime.now());
  String id() =>
      '${DateTime.now().microsecondsSinceEpoch}-${math.Random.secure().nextInt(1 << 30)}';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final s = MeetingStore(prefs)..load();
      for (final m in s.meetings) {
        if (_audio.supported) {
          m.audio = await _audio.exists(m.id);
        }
      }
      await s.save();
      if (!mounted) return;
      setState(() {
        _store = s;
        _showOnboarding = !(prefs.getBool(meetingOnboardingKey) ?? false);
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused ||
            state == AppLifecycleState.inactive) &&
        _recording &&
        !_paused &&
        !_busy) {
      unawaited(_togglePause());
    }
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _search.dispose();
    unawaited(_audio.dispose());
    super.dispose();
  }

  void snack(String key) {
    if (mounted)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t(key))));
  }

  Future<void> persist() async {
    await store.save();
    if (mounted) setState(() {});
  }

  Future<void> task(
    Future<void> Function() fn, {
    String label = 'processing',
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _busyLabel = label;
      _progress = null;
      _discard = false;
    });
    try {
      await fn();
    } catch (_) {
      snack('error');
    } finally {
      if (mounted)
        setState(() {
          _busy = false;
          _progress = null;
        });
    }
  }

  Future<bool> confirm(String key) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Semantics(
            identifier: 'apf-confirm-dialog-${key}',
            child: Text(t(key)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(t('cancel')),
            ),
            Semantics(
              identifier: 'apf-confirm-save',
              child: FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: Text(t('save')),
              ),
            ),
          ],
        ),
      ) ??
      false;
  void go(String page) {
    if (_busy || _recording) return;
    unawaited(_audio.stopPlayback());
    setState(() {
      _playing = false;
      _screen = page;
    });
  }

  Future<void> quota() async {
    snack('limit');
    if (_mobile) await _openPro();
  }

  Future<void> _newMeeting() async {
    final title = TextEditingController(), people = TextEditingController();
    String lang = 'auto';
    bool consent = false;
    final form = GlobalKey<FormState>();
    final result = await showMeetingFormDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, update) => AlertDialog(
          title: Text(t('newMeeting')),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      identifier: 'apf-meeting-title',
                      child: TextFormField(
                        controller: title,
                        decoration: InputDecoration(labelText: t('title')),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? t('title') : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Semantics(
                      identifier: 'apf-participants',
                      child: TextField(
                        controller: people,
                        decoration: InputDecoration(labelText: t('people')),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Semantics(
                      identifier: 'apf-new-language',
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.language),
                        title: Text(t('language')),
                        subtitle: Text(speechLanguageName(c, lang)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          final selected = await chooseSpeechLanguage(c, lang);
                          if (selected != null && c.mounted)
                            update(() => lang = selected);
                        },
                      ),
                    ),
                    Text(t('speechIndependent')),
                    const SizedBox(height: 6),
                    Text(t('speechQuality')),
                    const SizedBox(height: 10),
                    if (_audio.supported)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: consent,
                        onChanged: (v) => update(() => consent = v ?? false),
                        title: Text(t('consent')),
                      )
                    else
                      Text(t('webAudio')),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(t('cancel')),
            ),
            Semantics(
              identifier: 'apf-write-notes',
              child: OutlinedButton(
                onPressed: () {
                  if (form.currentState!.validate()) Navigator.pop(c, false);
                },
                child: Text(t('manual')),
              ),
            ),
            if (_audio.supported)
              FilledButton(
                onPressed: consent
                    ? () {
                        if (form.currentState!.validate())
                          Navigator.pop(c, true);
                      }
                    : null,
                child: Text(t('start')),
              ),
          ],
        ),
      ),
    );
    final name = title.text.trim(), participants = people.text.trim();
    title.dispose();
    people.dispose();
    if (result == null || !mounted) return;
    final m = Meeting(
      id: id(),
      title: name,
      people: participants,
      language: lang,
      created: DateTime.now().toIso8601String(),
      consent: consent,
    );
    await task(() async {
      store.meetings.insert(0, m);
      await persist();
      setState(() {
        _meeting = m;
        _screen = 'review';
      });
    });
    if (result && mounted) await _start(m);
  }

  Future<void> _start(Meeting m) async {
    if (!_audio.supported || m.audio) return;
    if (!m.consent) {
      if (!await confirm('consent')) return;
      m.consent = true;
      await persist();
    }
    if (!_pro && remaining('record') == 0) {
      await quota();
      return;
    }
    await task(() async {
      if (!await _audio.permission()) {
        snack('permission');
        return;
      }
      await _audio.start(m.id);
      _recordStarted = DateTime.now();
      _recordFree = !_pro;
      _watch.reset();
      _watch.start();
      setState(() {
        _recording = true;
        _paused = false;
        _screen = 'recorder';
      });
      _timer = Timer.periodic(const Duration(milliseconds: 160), (_) async {
        if (!_recording || _paused || !mounted) return;
        double level = 0.04;
        try {
          level = ((await _audio.amplitude() + 60) / 60)
              .clamp(0.04, 1.0)
              .toDouble();
        } catch (_) {}
        if (mounted && _recording)
          setState(() {
            _levels.removeAt(0);
            _levels.add(level);
          });
      });
    });
  }

  Future<void> _togglePause() async {
    if (_busy) return;
    await task(() async {
      if (_paused) {
        await _audio.resume();
        _watch.start();
      } else {
        await _audio.pause();
        _watch.stop();
      }
      setState(() => _paused = !_paused);
    });
  }

  Future<void> _stop() async {
    await task(() async {
      final ok = await _audio.stop();
      _watch.stop();
      _timer?.cancel();
      final m = _meeting!;
      m.seconds = _watch.elapsed.inSeconds;
      m.audio = ok;
      if (ok && _recordFree)
        store.allowance.charge('record', 1, _recordStarted!);
      setState(() {
        _recording = false;
        _paused = false;
        _screen = 'review';
      });
      await persist();
      if (!ok) snack('error');
    });
  }

  Future<void> _transcribe(Meeting m) async {
    if (!_audio.supported || !m.audio) return;
    if (!_pro && remaining('seconds') == 0) {
      await quota();
      return;
    }
    if (!await confirm('modelHint')) return;
    if (m.segments.isNotEmpty && !await confirm('appendHint')) return;
    final start = DateTime.now(), free = !_pro;
    await task(() async {
      await _audio.stopPlayback();
      await _audio.download();
      if (_discard) return;
      final segments = await _audio.transcribe(
        m.id,
        normalizeSpeechLanguage(m.language),
        (p) {
          if (mounted)
            setState(() => _progress = (p / 100).clamp(0.0, 1.0).toDouble());
        },
      );
      if (_discard) return;
      if (segments.isEmpty) {
        snack('noSpeech');
        return;
      }
      m.segments.addAll(segments);
      m.segments.sort((a, b) => a.seconds.compareTo(b.seconds));
      m.complete = false;
      if (free)
        store.allowance.charge('seconds', math.max(1, m.seconds), start);
      await persist();
    }, label: 'transcribe');
  }

  Future<void> _edit(Meeting m, [Segment? s]) async {
    final text = TextEditingController(text: s?.text ?? ''),
        speaker = TextEditingController(text: s?.speaker ?? ''),
        time = TextEditingController(text: '${s?.seconds ?? 0}');
    int kind = s?.kind ?? 0;
    final key = GlobalKey<FormState>();
    final ok = await showMeetingFormDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, update) => AlertDialog(
          title: Text(t(s == null ? 'add' : 'edit')),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Form(
                key: key,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      identifier: 'apf-entry-kind',
                      child: DropdownButtonFormField<int>(
                        initialValue: kind,
                        items: List.generate(
                          3,
                          (i) => DropdownMenuItem(
                            value: i,
                            child: Semantics(
                              identifier: 'apf-kind-option-${i}',
                              child: Text(
                                t(['transcript', 'decision', 'action'][i]),
                              ),
                            ),
                          ),
                        ),
                        onChanged: (v) => update(() => kind = v!),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      identifier: 'apf-entry-time',
                      child: TextFormField(
                        controller: time,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: t('time')),
                        validator: (v) => (int.tryParse(v ?? '') ?? -1) < 0
                            ? t('time')
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      identifier: 'apf-entry-speaker',
                      child: TextField(
                        controller: speaker,
                        decoration: InputDecoration(labelText: t('speaker')),
                      ),
                    ),
                    if (m.people.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        children: m.people
                            .split(',')
                            .where((p) => p.trim().isNotEmpty)
                            .map(
                              (p) => ActionChip(
                                label: Text(p.trim()),
                                onPressed: () => speaker.text = p.trim(),
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: 12),
                    Semantics(
                      identifier: 'apf-entry-text',
                      child: TextFormField(
                        controller: text,
                        minLines: 3,
                        maxLines: 8,
                        decoration: InputDecoration(labelText: t('text')),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? t('text') : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(t('cancel')),
            ),
            Semantics(
              identifier: 'apf-save-entry',
              child: FilledButton(
                onPressed: () {
                  if (key.currentState!.validate()) Navigator.pop(c, true);
                },
                child: Text(t('save')),
              ),
            ),
          ],
        ),
      ),
    );
    if (ok == true && mounted) {
      final target = s ?? Segment();
      target.seconds = int.parse(time.text);
      target.speaker = speaker.text.trim();
      target.text = text.text.trim();
      target.kind = kind;
      if (s == null) m.segments.add(target);
      m.segments.sort((a, b) => a.seconds.compareTo(b.seconds));
      m.complete = false;
      await task(persist);
    }
    text.dispose();
    speaker.dispose();
    time.dispose();
  }

  Future<void> _delete(Meeting m) async {
    if (await confirm('removeMeeting'))
      await task(() async {
        await _audio.stopPlayback();
        await _audio.delete(m.id);
        store.meetings.remove(m);
        await persist();
        setState(() {
          _meeting = null;
          _screen = 'library';
        });
      });
  }

  Future<void> _finish(Meeting m) async {
    await task(() async {
      await _audio.stopPlayback();
      m.complete = true;
      await persist();
      setState(() {
        _screen = 'library';
        _meeting = null;
        _adEligible = true;
      });
    });
    if (mounted &&
        _nativeMobile &&
        !_pro &&
        !context.read<AppBloc>().state.isOffline &&
        !_adAllowed) {
      try {
        await context.read<AdsConsentClient>().requestConsent();
        final allowed = await ConsentInformation.instance.canRequestAds();
        if (mounted) setState(() => _adAllowed = allowed);
      } catch (_) {}
    }
  }

  String _date(Meeting m) => DateFormat.yMMMd(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(DateTime.parse(m.created).toLocal());
  List<Segment> _selected(Meeting m) => m.segments
      .where((s) => s.kind >= 0 && s.kind < 3 && _sections[s.kind])
      .toList();
  String _line(Segment s) =>
      '${clock(s.seconds)}  ${t(['transcript', 'decision', 'action'][s.kind])}${s.speaker.isEmpty ? '' : ' · ${s.speaker}'}\n${s.text}';
  String _text(Meeting m) =>
      '${m.title}\n${_date(m)} · ${clock(m.seconds)}\n${m.people}\n\n${_selected(m).map(_line).join('\n\n')}';
  Future<bool> _saveFile(String filename, Uint8List bytes) async {
    final result = await FilePicker.platform.saveFile(
      fileName: filename,
      bytes: bytes,
    );
    return result != null || kIsWeb;
  }

  Future<void> _export(Meeting m, String type) async {
    if (type == 'pdf' && !_pro && remaining('pdf') == 0) {
      await quota();
      return;
    }
    final started = DateTime.now(), free = !_pro;
    await task(() async {
      Uint8List bytes;
      String ext;
      if (type == 'pdf') {
        final regular = pw.Font.ttf(
          await rootBundle.load(
            'packages/app_ui/assets/fonts/NotoSansDisplay-Regular.ttf',
          ),
        );
        final bold = pw.Font.ttf(
          await rootBundle.load(
            'packages/app_ui/assets/fonts/NotoSansDisplay-SemiBold.ttf',
          ),
        );
        final doc = pw.Document(
          theme: pw.ThemeData.withFont(base: regular, bold: bold),
        );
        final title = m.title,
            meta = '${_date(m)} · ${clock(m.seconds)}\n${m.people}';
        final rows = _selected(m).map((s) => _line(s)).toList();
        doc.addPage(
          pw.MultiPage(
            pageFormat: PdfPageFormat.a4,
            maxPages: 500,
            margin: const pw.EdgeInsets.all(42),
            header: (_) => pw.Text(
              t('app'),
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.indigo),
            ),
            footer: (c) => pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                '${c.pageNumber} / ${c.pagesCount}',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ),
            build: (_) => [
              pw.SizedBox(height: 12),
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 25,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.indigo900,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(meta),
              pw.Divider(),
              for (final line in rows) ...[
                pw.Text(line, style: const pw.TextStyle(fontSize: 11)),
                pw.SizedBox(height: 12),
              ],
            ],
          ),
        );
        bytes = await doc.save();
        ext = 'pdf';
      } else if (type == 'audio') {
        bytes = await _audio.bytes(m.id);
        ext = 'wav';
      } else {
        bytes = Uint8List.fromList(utf8.encode(_text(m)));
        ext = 'txt';
      }
      if (await _saveFile('meeting-${m.id}.$ext', bytes)) {
        if (type == 'pdf' && free) {
          store.allowance.charge('pdf', 1, started);
          await persist();
        }
        snack('saved');
      }
    });
  }

  Future<String?> _pass(bool backup) async {
    final first = TextEditingController(), second = TextEditingController();
    final key = GlobalKey<FormState>();
    final value = await showMeetingFormDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t(backup ? 'backup' : 'restore')),
        content: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t('passHint')),
              const SizedBox(height: 12),
              TextFormField(
                controller: first,
                obscureText: true,
                decoration: InputDecoration(labelText: t('passphrase')),
                validator: (v) => (v ?? '').length < 8 ? t('passphrase') : null,
              ),
              if (backup)
                TextFormField(
                  controller: second,
                  obscureText: true,
                  decoration: InputDecoration(labelText: t('confirmPass')),
                  validator: (v) => v != first.text ? t('confirmPass') : null,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(t('cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(c, first.text);
            },
            child: Text(t('save')),
          ),
        ],
      ),
    );
    first.dispose();
    second.dispose();
    return value;
  }

  Future<void> _backup() async {
    final pass = await _pass(true);
    if (pass == null) return;
    await task(() async {
      final payload = Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'version': 1,
            'meetings': store.meetings.map((m) => m.toJson()).toList(),
          }),
        ),
      );
      final encrypted = await AesEncryptionClient().encrypt(
        clearText: payload,
        passphrase: pass,
      );
      if (await _saveFile(
        'meeting-notes-${dayKey(DateTime.now())}.json',
        encrypted.toBytes(),
      ))
        snack('saved');
    });
  }

  Future<void> _restore() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (picked == null || !mounted) return;
    final pass = await _pass(false);
    if (pass == null) return;
    await task(() async {
      final raw = picked.files.single.bytes!;
      if (raw.length > 30 * 1024 * 1024) throw FormatException('Large backup');
      final clear = await AesEncryptionClient().decrypt(
        encryptedData: EncryptedData.fromBytes(raw),
        passphrase: pass,
      );
      final j = jsonDecode(utf8.decode(clear)) as Map<String, dynamic>;
      if (j['version'] != 1) throw FormatException('Version');
      final restored = (j['meetings'] as List).map((e) {
        final original = Meeting.fromJson(Map<String, dynamic>.from(e as Map));
        return Meeting(
          id: id(),
          created: original.created,
          title: original.title,
          people: original.people,
          language: normalizeSpeechLanguage(original.language),
          seconds: original.seconds,
          complete: original.complete,
          consent: original.consent,
          segments: original.segments,
        );
      }).toList();
      for (final m in restored) {
        DateTime.parse(m.created);
        if (m.seconds < 0 ||
            m.segments.any((s) => s.kind < 0 || s.kind > 2 || s.seconds < 0))
          throw FormatException('Invalid meeting');
      }
      if (!mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(t('restoreHint')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text('${restored.length}'),
                  for (final m in restored.take(20))
                    ListTile(title: Text(m.title), subtitle: Text(_date(m))),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(t('cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(t('restore')),
            ),
          ],
        ),
      );
      if (ok == true) {
        store.meetings.insertAll(0, restored);
        await persist();
        snack('saved');
      }
    });
  }

  Future<void> _importText() async {
    await task(() async {
      final f = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt'],
        withData: true,
      );
      if (f == null) return;
      final file = f.files.single;
      if (file.size > 5 * 1024 * 1024) throw FormatException('Too large');
      final text = utf8.decode(file.bytes!);
      final m = Meeting(
        id: id(),
        title: file.name,
        people: '',
        language: Localizations.localeOf(context).languageCode,
        created: DateTime.now().toIso8601String(),
        segments: [Segment(text: text)],
      );
      store.meetings.insert(0, m);
      await persist();
      setState(() {
        _meeting = m;
        _screen = 'review';
      });
    });
  }

  Future<void> _openPro() async {
    if (!_mobile) {
      snack('purchaseHint');
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (c) => BlocProvider(
        create: (_) => SubscriptionsBloc(
          purchaseRepository: context.read<PurchaseRepository>(),
          userRepository: context.read<UserRepository>(),
        )..add(SubscriptionsRequested()),
        child: const _ProDialog(),
      ),
    );
  }

  Widget heading(String title, [String? subtitle]) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        t(title),
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 8),
        Text(t(subtitle), style: Theme.of(context).textTheme.bodyLarge),
      ],
    ],
  );
  Widget panel(Widget child) => Card(
    margin: EdgeInsets.zero,
    child: Padding(padding: const EdgeInsets.all(20), child: child),
  );
  Widget _allowance(bool pro) {
    final entries = [
      ('record', 'recordings'),
      ('seconds', 'minutes'),
      ('pdf', 'pdfs'),
    ];
    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('today'),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 22,
            runSpacing: 16,
            children: [
              for (final entry in entries)
                SizedBox(
                  width: 140,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t(entry.$2)),
                      const SizedBox(height: 6),
                      Text(
                        pro
                            ? t('unlimited')
                            : entry.$1 == 'seconds'
                            ? '${(remaining(entry.$1) / 60).toStringAsFixed(1)} / 30'
                            : '${remaining(entry.$1)} / ${Allowance.caps[entry.$1]}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (!pro)
                        LinearProgressIndicator(
                          value:
                              remaining(entry.$1) / Allowance.caps[entry.$1]!,
                        ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(t('reset')),
          if (!pro && _mobile)
            TextButton(onPressed: _openPro, child: Text(t('upgrade'))),
        ],
      ),
    );
  }

  Widget _library(bool pro) {
    final scheme = Theme.of(context).colorScheme;
    final matches = store.meetings
        .where(
          (m) =>
              m.matches(_search.text) &&
              (_filter == 0 ||
                  (_filter == 1 && !m.complete) ||
                  (_filter == 2 && m.complete)),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xff19254a), Color(0xff5946b2)],
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.graphic_eq_rounded,
                color: Color(0xffd0c8ff),
                size: 40,
              ),
              const SizedBox(height: 14),
              Text(
                t('private'),
                style: const TextStyle(
                  color: Color(0xffd0c8ff),
                  fontSize: 11,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t('hero'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                t('intro'),
                style: const TextStyle(color: Color(0xffe8e5fa), height: 1.5),
              ),
              const SizedBox(height: 20),
              Semantics(
                identifier: 'apf-new-meeting',
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xff30235c),
                  ),
                  onPressed: _busy ? null : _newMeeting,
                  icon: const Icon(Icons.add),
                  label: Text(t('newMeeting')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _allowance(pro),
        const SizedBox(height: 24),
        heading('library'),
        const SizedBox(height: 12),
        Semantics(
          identifier: 'apf-library-search',
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: t('search'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: List.generate(
            3,
            (i) => Semantics(
              identifier: 'apf-filter-${i}',
              child: ChoiceChip(
                label: Text(t(['all', 'draft', 'complete'][i])),
                selected: _filter == i,
                onSelected: (_) => setState(() => _filter = i),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (matches.isEmpty)
          panel(
            Column(
              children: [
                Icon(
                  Icons.folder_open_rounded,
                  size: 48,
                  color: scheme.primary,
                ),
                const SizedBox(height: 12),
                Semantics(
                  identifier:
                      'apf-library-${store.meetings.isEmpty ? "empty" : "no-results"}',
                  child: Text(
                    t(store.meetings.isEmpty ? 'empty' : 'noResults'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (store.meetings.isEmpty) ...[
                  const SizedBox(height: 8),
                  Text(t('emptyHint'), textAlign: TextAlign.center),
                  Semantics(
                    identifier: 'apf-example',
                    child: TextButton(
                      onPressed: () async {
                        final m = Meeting(
                          id: id(),
                          title: t('exampleTitle'),
                          people: '',
                          language: Localizations.localeOf(
                            context,
                          ).languageCode,
                          created: DateTime.now().toIso8601String(),
                          segments: [Segment(kind: 1, text: t('exampleText'))],
                        );
                        await task(() async {
                          store.meetings.insert(0, m);
                          await persist();
                          setState(() {
                            _meeting = m;
                            _screen = 'review';
                          });
                        });
                      },
                      child: Text(t('example')),
                    ),
                  ),
                ],
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (c, b) {
              final cols = b.maxWidth >= 680 ? 2 : 1;
              final width = (b.maxWidth - (cols - 1) * 12) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final m in matches)
                    SizedBox(
                      width: width,
                      child: Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: Semantics(
                          identifier:
                              'apf-library-meeting-${store.meetings.indexOf(m)}',
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _meeting = m;
                                _screen = 'review';
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor:
                                            scheme.primaryContainer,
                                        child: Icon(
                                          m.audio
                                              ? Icons.graphic_eq
                                              : Icons.description_outlined,
                                          color: scheme.onPrimaryContainer,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          m.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      const Icon(Icons.chevron_right),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text('${_date(m)} · ${clock(m.seconds)}'),
                                  if (m.people.isNotEmpty)
                                    Text(
                                      m.people,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  const SizedBox(height: 10),
                                  Text(
                                    m.segments.isEmpty
                                        ? t('draft')
                                        : m.segments.first.text,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Chip(
                                    label: Text(
                                      t(m.complete ? 'complete' : 'draft'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _recorder() {
    return panel(
      Column(
        children: [
          Text(
            _meeting!.title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Chip(
            avatar: Icon(
              _paused ? Icons.pause : Icons.fiber_manual_record,
              color: _paused ? null : Colors.red,
            ),
            label: Text(t(_paused ? 'paused' : 'recording')),
          ),
          const SizedBox(height: 20),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              clock(_watch.elapsed.inSeconds),
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w300,
                fontFeatures: const [],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 100,
            child: CustomPaint(
              painter: _WavePainter(
                List.of(_levels),
                Theme.of(context).colorScheme.primary,
              ),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 20),
          Text(t('recordHint'), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _togglePause,
                icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
                label: Text(t(_paused ? 'resume' : 'pause')),
              ),
              FilledButton.icon(
                onPressed: _busy ? null : _stop,
                icon: const Icon(Icons.stop),
                label: Text(t('stop')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _review(Meeting m) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          m.title,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          '${_date(m)} · ${clock(m.seconds)}${m.people.isEmpty ? '' : ' · ${m.people}'}',
        ),
        const SizedBox(height: 16),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t('reviewHint')),
              Semantics(
                identifier: 'apf-review-language-${m.language}',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.language),
                  title: Text(t('speechChange')),
                  subtitle: Text(speechLanguageName(context, m.language)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _busy
                      ? null
                      : () async {
                          final selected = await chooseSpeechLanguage(
                            context,
                            m.language,
                          );
                          if (selected == null || !mounted) return;
                          await task(() async {
                            m.language = selected;
                            await persist();
                          });
                        },
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (m.audio && _audio.supported) ...[
                    OutlinedButton.icon(
                      onPressed: _busy
                          ? null
                          : () async {
                              if (_playing) {
                                await _audio.stopPlayback();
                                if (mounted) setState(() => _playing = false);
                              } else {
                                setState(() => _playing = true);
                                try {
                                  await _audio.play(m.id);
                                } catch (_) {
                                  snack('error');
                                } finally {
                                  if (mounted) setState(() => _playing = false);
                                }
                              }
                            },
                      icon: Icon(_playing ? Icons.stop : Icons.play_arrow),
                      label: Text(t(_playing ? 'stopPlay' : 'play')),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _busy ? null : () => _transcribe(m),
                      icon: const Icon(Icons.auto_awesome),
                      label: Text(t('transcribe')),
                    ),
                  ],
                  if (!m.audio && _audio.supported)
                    FilledButton.tonalIcon(
                      onPressed: _busy ? null : () => _start(m),
                      icon: const Icon(Icons.mic),
                      label: Text(t('start')),
                    ),
                  Semantics(
                    identifier: 'apf-export',
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => go('export'),
                      icon: const Icon(Icons.ios_share),
                      label: Text(t('export')),
                    ),
                  ),
                  Semantics(
                    identifier: 'apf-delete-meeting',
                    child: TextButton.icon(
                      onPressed: _busy ? null : () => _delete(m),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(t('delete')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(child: heading('transcript')),
            Semantics(
              identifier: 'apf-add-entry',
              child: FilledButton.tonalIcon(
                onPressed: _busy ? null : () => _edit(m),
                icon: const Icon(Icons.add),
                label: Text(t('add')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (m.segments.isEmpty) panel(Text(t('emptyHint'))),
        for (final s in m.segments) ...[
          panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      clock(s.seconds),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Semantics(
                      identifier:
                          'apf-entry-kind-${m.segments.indexOf(s)}-${s.kind}',
                      child: Chip(
                        label: Text(
                          t(['transcript', 'decision', 'action'][s.kind]),
                        ),
                      ),
                    ),
                    if (s.speaker.isNotEmpty)
                      Semantics(
                        identifier:
                            'apf-entry-speaker-${m.segments.indexOf(s)}',
                        child: Chip(
                          avatar: const Icon(Icons.person_outline, size: 16),
                          label: Text(s.speaker),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Semantics(
                  identifier: 'apf-saved-entry-${m.segments.indexOf(s)}',
                  child: SelectableText(
                    s.text,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Semantics(
                      identifier: 'apf-edit-entry-${m.segments.indexOf(s)}',
                      child: IconButton(
                        tooltip: t('edit'),
                        onPressed: _busy ? null : () => _edit(m, s),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ),
                    Semantics(
                      identifier: 'apf-delete-entry-${m.segments.indexOf(s)}',
                      child: IconButton(
                        tooltip: t('delete'),
                        onPressed: _busy
                            ? null
                            : () async {
                                if (await confirm('removeEntry')) {
                                  m.segments.remove(s);
                                  m.complete = false;
                                  await task(persist);
                                }
                              },
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 10),
        Semantics(
          identifier: 'apf-finish-review',
          child: FilledButton.icon(
            onPressed: _busy ? null : () => _finish(m),
            icon: const Icon(Icons.check_circle_outline),
            label: Text(t('reviewDone')),
          ),
        ),
      ],
    );
  }

  Widget _exportView(Meeting m) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      heading('preview', 'exportWarning'),
      const SizedBox(height: 16),
      panel(
        Column(
          children: [
            for (int i = 0; i < 3; i++)
              Semantics(
                identifier: 'apf-export-section-${i}',
                child: CheckboxListTile(
                  value: _sections[i],
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _sections[i] = v ?? false),
                  title: Text(t(['transcript', 'decision', 'action'][i])),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      panel(
        Semantics(
          identifier:
              'apf-export-preview-${_sections.map((v) => v ? 1 : 0).join()}',
          child: SelectableText(
            _text(m),
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(height: 1.55),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          FilledButton.icon(
            onPressed: _busy ? null : () => _export(m, 'pdf'),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: Text(t('pdf')),
          ),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _export(m, 'txt'),
            icon: const Icon(Icons.description_outlined),
            label: Text(t('plain')),
          ),
          if (m.audio && _audio.supported)
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _export(m, 'audio'),
              icon: const Icon(Icons.audio_file_outlined),
              label: Text(t('audio')),
            ),
        ],
      ),
    ],
  );
  Widget _settings(bool pro) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      heading('settings'),
      Semantics(
        identifier: 'apf-replay-onboarding',
        child: ListTile(
          leading: const Icon(Icons.auto_awesome_outlined),
          title: Text(meetingOnboardingReplayLabel(context)),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy ? null : () => setState(() => _showOnboarding = true),
        ),
      ),
      if (meetingMobilePreview)
        SwitchListTile(
          title: Text(t('previewToggle')),
          value: _previewBannerEnabled,
          onChanged: (value) => setState(() => _previewBannerEnabled = value),
        ),

      const SizedBox(height: 18),
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              identifier:
                  'apf-appearance-${Localizations.localeOf(context).languageCode}',
              child: Text(
                t('appearance'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final mode in ThemeMode.values)
                  Semantics(
                    identifier:
                        'apf-theme-${mode.name}-${context.watch<ThemeModeBloc>().state == mode}',
                    child: ChoiceChip(
                      label: Text(t(mode.name)),
                      selected: context.watch<ThemeModeBloc>().state == mode,
                      onSelected: (_) => context.read<ThemeModeBloc>().add(
                        ThemeModeChanged(mode),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Semantics(
              identifier: 'apf-ui-language',
              child: DropdownButtonFormField<String>(
                initialValue: Localizations.localeOf(context).languageCode,
                decoration: InputDecoration(labelText: t('appLanguage')),
                items: languageNames.keys
                    .map(
                      (code) => DropdownMenuItem(
                        value: code,
                        child: Semantics(
                          identifier: 'apf-ui-option-${code}',
                          child: Text(meetingUiLanguage(context, code)),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) unawaited(selectMeetingLocale(v));
                },
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _allowance(pro),
      const SizedBox(height: 16),
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t('data'), style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(t('backupHint')),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(t('backup')),
              onTap: _busy ? null : _backup,
            ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: Text(t('restore')),
              onTap: _busy ? null : _restore,
            ),
            ListTile(
              leading: const Icon(Icons.file_open_outlined),
              title: Text(t('importText')),
              onTap: _busy ? null : _importText,
            ),
            Semantics(
              identifier: 'apf-clear-all',
              child: ListTile(
                leading: const Icon(Icons.delete_forever_outlined),
                title: Text(t('clear')),
                onTap: _busy
                    ? null
                    : () async {
                        if (await confirm('clearHint'))
                          await task(() async {
                            for (final m in store.meetings) {
                              await _audio.delete(m.id);
                            }
                            store.meetings.clear();
                            await persist();
                          });
                      },
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t('privacy'), style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(t('privacyHint')),
            if (_audio.supported) ...[
              const SizedBox(height: 16),
              Text(t('modelHint')),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => task(() async {
                        await _audio.download();
                        snack('saved');
                      }, label: 'download'),
                child: Text(t('download')),
              ),
            ],
            if (_nativeMobile)
              TextButton(
                onPressed: _busy
                    ? null
                    : () async {
                        try {
                          await ConsentForm.showPrivacyOptionsForm((_) {});
                          final allowed = await ConsentInformation.instance
                              .canRequestAds();
                          if (mounted) setState(() => _adAllowed = allowed);
                        } catch (_) {
                          snack('error');
                        }
                      },
                child: Text(t('adsPrivacy')),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t(pro ? 'active' : 'pro'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(t('benefits')),
            Text(t('purchaseHint')),
            if (_mobile)
              FilledButton(onPressed: _openPro, child: Text(t('plans'))),
          ],
        ),
      ),
    ],
  );
  @override
  Widget build(BuildContext context) {
    if (_showOnboarding) {
      return MeetingOnboarding(onComplete: _finishOnboarding);
    }
    final app = context.watch<AppBloc>().state;
    final pro = app.isUserSubscribed;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final large = MediaQuery.sizeOf(context).width >= 1024;
    final root = _screen == 'library' || _screen == 'settings';
    final navIndex = _screen == 'settings' ? 1 : 0;
    final showAd =
        _screen == 'library' &&
        !pro &&
        !_busy &&
        (meetingMobilePreview
            ? _previewBannerEnabled
            : (_adEligible && _adAllowed && _nativeMobile && !app.isOffline));
    Widget content;
    if (_loadFailed) {
      content = Center(child: Text(t('error')));
    } else if (_store == null) {
      content = const Center(child: CircularProgressIndicator());
    } else {
      final body = switch (_screen) {
        'settings' => _settings(pro),
        'recorder' => _recorder(),
        'review' => _review(_meeting!),
        'export' => _exportView(_meeting!),
        _ => _library(pro),
      };
      content = Column(
        children: [
          if (meetingMobilePreview)
            Material(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Center(
                  child: Text(
                    t('previewMode'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ),
            ),

          if (_busy)
            Material(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(t(_discard ? 'discarding' : _busyLabel)),
                        ),
                        if (_busyLabel == 'transcribe' && !_discard)
                          TextButton(
                            onPressed: () => setState(() => _discard = true),
                            child: Text(t('discard')),
                          ),
                      ],
                    ),
                    LinearProgressIndicator(value: _progress),
                  ],
                ),
              ),
            ),
          Expanded(
            child: AbsorbPointer(
              absorbing: _busy,
              child: Semantics(
                identifier: 'apf-workspace-scroll',
                child: SingleChildScrollView(
                  key: PageStorageKey(_screen),
                  padding: EdgeInsets.all(large ? 32 : 18),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 940),
                      child: body,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (showAd)
            (meetingMobilePreview
                ? const MeetingPreviewBanner()
                : const _IdleBanner()),
        ],
      );
    }
    return PopScope(
      canPop: root && !_busy && !_recording,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !root && !_busy && !_recording)
          go(_screen == 'export' ? 'review' : 'library');
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: !root && !_recording
              ? IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: _busy
                      ? null
                      : () => go(_screen == 'export' ? 'review' : 'library'),
                  icon: const Icon(Icons.arrow_back),
                )
              : null,
          title: Row(
            children: [
              Icon(
                Icons.graphic_eq,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  t('app'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          actions: [
            if (_mobile && root)
              IconButton(
                tooltip: t(pro ? 'active' : 'upgrade'),
                onPressed: _busy ? null : _openPro,
                icon: const Icon(Icons.workspace_premium_outlined),
              ),
          ],
        ),
        body: SafeArea(
          child: Row(
            children: [
              if (wide && root)
                NavigationRail(
                  extended: large,
                  selectedIndex: navIndex,
                  onDestinationSelected: _busy
                      ? null
                      : (i) => go(i == 0 ? 'library' : 'settings'),
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.folder_open_outlined),
                      label: Text(t('library')),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.settings_outlined),
                      label: Text(t('settings')),
                    ),
                  ],
                ),
              if (wide && root) const VerticalDivider(width: 1),
              Expanded(child: content),
            ],
          ),
        ),
        bottomNavigationBar: !wide && root
            ? NavigationBar(
                selectedIndex: navIndex,
                onDestinationSelected: _busy
                    ? null
                    : (i) => go(i == 0 ? 'library' : 'settings'),
                destinations: [
                  NavigationDestination(
                    icon: Semantics(
                      identifier: 'apf-nav-library',
                      child: const Icon(Icons.folder_open_outlined),
                    ),
                    label: t('library'),
                  ),
                  NavigationDestination(
                    icon: Semantics(
                      identifier: 'apf-nav-settings',
                      child: const Icon(Icons.settings_outlined),
                    ),
                    label: t('settings'),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.levels, this.color);
  final List<double> levels;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(2.0, size.width / levels.length * .48);
    for (int i = 0; i < levels.length; i++) {
      final x = (i + .5) * size.width / levels.length,
          h = levels[i] * size.height * .44;
      canvas.drawLine(
        Offset(x, size.height / 2 - h),
        Offset(x, size.height / 2 + h),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) => true;
}

class _IdleBanner extends StatefulWidget {
  const _IdleBanner();
  @override
  State<_IdleBanner> createState() => _IdleBannerState();
}

class _IdleBannerState extends State<_IdleBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  int _width = 0;
  int _generation = 0;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width =
        (MediaQuery.sizeOf(context).width -
                (MediaQuery.sizeOf(context).width >= 1024
                    ? 280
                    : MediaQuery.sizeOf(context).width >= 600
                    ? 100
                    : 0) -
                16)
            .floor()
            .clamp(1, 900)
            .toInt();
    if (width != _width) {
      _width = width;
      unawaited(_load(width));
    }
  }

  Future<void> _load(int width) async {
    final generation = ++_generation;
    _ad?.dispose();
    _ad = null;
    _loaded = false;
    final android = defaultTargetPlatform == TargetPlatform.android;
    final unit = kDebugMode
        ? (android
              ? 'ca-app-pub-3940256099942544/6300978111'
              : 'ca-app-pub-3940256099942544/2934735716')
        : (android
              ? const String.fromEnvironment('ADMOB_ANDROID_BANNER_ID')
              : const String.fromEnvironment('ADMOB_IOS_BANNER_ID'));
    if (unit.isEmpty) return;
    try {
      if (width < 200) return;
      final size =
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
      if (!mounted || generation != _generation || size == null) return;
      final ad = BannerAd(
        adUnitId: unit,
        size: size,
        request: const AdRequest(nonPersonalizedAds: true),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted || generation != _generation) {
              ad.dispose();
              return;
            }
            setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            if (mounted && generation == _generation)
              setState(() => _ad = null);
          },
        ),
      );
      _ad = ad;
      await ad.load();
    } catch (_) {
      if (mounted && generation == _generation) setState(() => _loaded = false);
    }
  }

  @override
  void dispose() {
    _generation++;
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: Center(
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: AdWidget(ad: ad),
        ),
      ),
    );
  }
}

class _ProDialog extends StatefulWidget {
  const _ProDialog();
  @override
  State<_ProDialog> createState() => _ProDialogState();
}

class _ProDialogState extends State<_ProDialog> {
  Map<String, String> _prices = {};
  bool _loading = true, _restoring = false;
  StreamSubscription<PurchaseUpdate>? _updates;
  bool _restoreFailed = false;
  String t(String key) => meetingText(context, key);
  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (kDebugMode && const bool.fromEnvironment('USE_FAKE_PURCHASE_CLIENT')) {
      if (mounted)
        setState(() {
          _prices = {'basic': '4.99', 'plus': '39.99', 'lifetime': '99.99'};
          _loading = false;
        });
      return;
    }
    try {
      final offerings = await rc.Purchases.getOfferings();
      final packages = offerings.current?.availablePackages ?? [];
      if (mounted)
        setState(
          () => _prices = {
            for (final p in packages)
              p.storeProduct.identifier: p.storeProduct.priceString,
          },
        );
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _restore() async {
    setState(() => _restoring = true);
    final repo = context.read<PurchaseRepository>(),
        user = context.read<UserRepository>();
    _restoreFailed = false;
    _updates = repo.purchaseUpdate.listen(
      (_) {},
      onError: (Object e, StackTrace s) {
        _restoreFailed = true;
      },
    );
    try {
      await repo.restorePurchases();
      await user.updateSubscriptionPlan();
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t(_restoreFailed ? 'error' : 'checked'))),
        );
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t('error'))));
    } finally {
      await _updates?.cancel();
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  void dispose() {
    _updates?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SubscriptionsBloc, SubscriptionsState>(
      listener: (c, s) {
        if (s.purchaseStatus == PurchaseStatus.completed)
          Navigator.pop(context);
        if (s.purchaseStatus == PurchaseStatus.failed)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(t('error'))));
      },
      builder: (c, s) {
        final pending = s.purchaseStatus == PurchaseStatus.pending;
        return Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t('pro'),
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        tooltip: t('close'),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(t('benefits')),
                  const SizedBox(height: 18),
                  if (_loading || pending || _restoring)
                    const LinearProgressIndicator(),
                  if (!_loading && s.subscriptions.isEmpty) ...[
                    Text(t('storeUnavailable')),
                    TextButton(
                      onPressed: () {
                        setState(() => _loading = true);
                        unawaited(_load());
                        context.read<SubscriptionsBloc>().add(
                          SubscriptionsRequested(),
                        );
                      },
                      child: Text(t('retry')),
                    ),
                  ],
                  for (final sub in s.subscriptions)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              t(
                                sub.type == ProductType.lifetime
                                    ? 'lifetime'
                                    : sub.price.annual != null
                                    ? 'annual'
                                    : 'monthly',
                              ),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            if (_prices.containsKey(sub.id))
                              Text(
                                kDebugMode &&
                                        const bool.fromEnvironment(
                                          'USE_FAKE_PURCHASE_CLIENT',
                                        )
                                    ? '${NumberFormat.simpleCurrency(locale: Localizations.localeOf(context).toLanguageTag(), name: 'USD').format(double.parse(_prices[sub.id]!))} · ${t('testPrice')}'
                                    : _prices[sub.id]!,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              )
                            else
                              Text(t('storeUnavailable')),
                            Text(
                              t(
                                sub.type == ProductType.lifetime
                                    ? 'oneTime'
                                    : 'renew',
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed:
                                  pending ||
                                      _restoring ||
                                      !_prices.containsKey(sub.id)
                                  ? null
                                  : () => context.read<SubscriptionsBloc>().add(
                                      SubscriptionPurchaseRequested(
                                        subscription: sub,
                                      ),
                                    ),
                              child: Text(t('buy')),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(t('purchaseHint')),
                  TextButton(
                    onPressed: pending || _restoring ? null : _restore,
                    child: Text(
                      t(
                        meetingMobilePreview
                            ? 'previewRestore'
                            : 'restorePurchase',
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      if (meetingMobilePreview) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(t('previewManage'))),
                        );
                        return;
                      }
                      final url = defaultTargetPlatform == TargetPlatform.iOS
                          ? 'https://apps.apple.com/account/subscriptions'
                          : 'https://play.google.com/store/account/subscriptions';
                      if (!await launchUrl(
                            Uri.parse(url),
                            mode: LaunchMode.externalApplication,
                          ) &&
                          mounted)
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(t('error'))));
                    },
                    child: Text(t('managePurchase')),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
