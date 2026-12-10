import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'strings.dart';

const meetingOnboardingKey = 'meeting_onboarding_completed_v1';

/// Completion is stored independently of meetings and subscription state.
Future<void> completeMeetingOnboarding() async {
  final prefs = await SharedPreferences.getInstance();
  if (!await prefs.setBool(meetingOnboardingKey, true)) {
    throw StateError('Could not save onboarding preference');
  }
}

List<String> _labels(BuildContext context) {
  final l = meetingLocalization(Localizations.localeOf(context));
  return [
    l.meetingOnboarding0,
    l.meetingOnboarding1,
    l.meetingOnboarding2,
    l.meetingOnboarding3,
    l.meetingOnboarding4,
    l.meetingOnboarding5,
    l.meetingOnboarding6,
    l.meetingOnboarding7,
    l.meetingOnboarding8,
    l.meetingOnboarding9,
    l.meetingOnboarding10,
    l.meetingOnboarding11,
    l.meetingOnboarding12,
    l.meetingOnboarding13,
    l.meetingOnboarding14,
    l.meetingOnboarding15,
    l.meetingOnboarding16,
    l.meetingOnboarding17,
    l.meetingOnboarding18,
    l.meetingOnboarding19,
    l.meetingOnboarding20,
    l.meetingOnboarding21,
    l.meetingOnboarding22,
  ];
}

String meetingOnboardingReplayLabel(BuildContext context) =>
    _labels(context)[15];

class MeetingOnboarding extends StatefulWidget {
  const MeetingOnboarding({required this.onComplete, super.key});
  final Future<void> Function() onComplete;

  @override
  State<MeetingOnboarding> createState() => _MeetingOnboardingState();
}

class _MeetingOnboardingState extends State<MeetingOnboarding> {
  int _step = 0;
  bool _saving = false;
  bool _changingLanguage = false;
  bool _error = false;

  Future<void> _finish() async {
    if (_saving || _changingLanguage) return;
    setState(() {
      _saving = true;
      _error = false;
    });
    try {
      await widget.onComplete();
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _language(String? value) async {
    if (value == null || _saving || _changingLanguage) return;
    setState(() {
      _changingLanguage = true;
      _error = false;
    });
    try {
      await selectMeetingLocale(value);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _changingLanguage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _labels(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final disabled = _saving || _changingLanguage;
    final art = _OnboardingArt(step: _step, labels: s);
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          s[_step * 3],
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.primary,
            letterSpacing: 1.7,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Semantics(
          identifier: 'apf-onboarding-step-${_step}',
          child: Text(
            s[_step * 3 + 1],
            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.8,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          s[_step * 3 + 2],
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.55,
          ),
        ),
      ],
    );
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        wide ? 36 : 20,
                        12,
                        wide ? 36 : 20,
                        8,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.graphic_eq,
                            color: colors.primary,
                            size: 29,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tr(context, 'app'),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Semantics(
                            identifier: 'apf-skip-onboarding',
                            child: TextButton(
                              onPressed: disabled ? null : _finish,
                              child: Text(s[9]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        key: ValueKey(_step),
                        padding: EdgeInsets.symmetric(
                          horizontal: wide ? 36 : 22,
                          vertical: 16,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: (constraints.maxHeight - 250)
                                .clamp(0.0, 800.0)
                                .toDouble(),
                          ),
                          child: Center(
                            child: wide
                                ? Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(child: art),
                                      const SizedBox(width: 48),
                                      Expanded(child: copy),
                                    ],
                                  )
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      art,
                                      const SizedBox(height: 26),
                                      copy,
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        wide ? 36 : 20,
                        6,
                        wide ? 36 : 20,
                        12,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Semantics(
                                label: '${s[16]} ${_step + 1} / 3',
                                child: Row(
                                  children: [
                                    for (int i = 0; i < 3; i++)
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        margin:
                                            const EdgeInsetsDirectional.only(
                                              end: 5,
                                            ),
                                        width: _step == i ? 24 : 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: _step == i
                                              ? colors.primary
                                              : colors.outlineVariant,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              Flexible(
                                child: Semantics(
                                  identifier: 'apf-onboarding-language',
                                  child: DropdownButton<String>(
                                    isExpanded: true,
                                    underline: const SizedBox.shrink(),
                                    value:
                                        languageNames.containsKey(
                                          Localizations.localeOf(
                                            context,
                                          ).languageCode,
                                        )
                                        ? Localizations.localeOf(
                                            context,
                                          ).languageCode
                                        : 'en',
                                    items: languageNames.entries
                                        .map(
                                          (entry) => DropdownMenuItem(
                                            value: entry.key,
                                            child: Text(
                                              meetingUiLanguage(
                                                context,
                                                entry.key,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: disabled ? null : _language,
                                    hint: Text(s[13]),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_error)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                s[14],
                                style: TextStyle(color: colors.error),
                              ),
                            ),
                          if (disabled) const LinearProgressIndicator(),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              if (_step > 0) ...[
                                Semantics(
                                  identifier: 'apf-onboarding-back',
                                  child: OutlinedButton(
                                    onPressed: disabled
                                        ? null
                                        : () => setState(() => _step--),
                                    child: Text(s[12]),
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                              Expanded(
                                child: Semantics(
                                  identifier: 'apf-onboarding-next',
                                  child: FilledButton(
                                    key: const Key('meeting-onboarding-next'),
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(0, 54),
                                    ),
                                    onPressed: disabled
                                        ? null
                                        : _step == 2
                                        ? _finish
                                        : () => setState(() => _step++),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            s[_step == 2 ? 11 : 10],
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          _step == 2
                                              ? Icons.check
                                              : Icons.arrow_forward,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OnboardingArt extends StatelessWidget {
  const _OnboardingArt({required this.step, required this.labels});
  final int step;
  final List<String> labels;
  @override
  Widget build(BuildContext context) {
    const ink = Color(0xff1d2a52);
    const violet = Color(0xff5844a6);
    const lavender = Color(0xffddd3ff);
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [ink, violet],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  [Icons.graphic_eq, Icons.mic_none, Icons.lock_outline][step],
                  color: lavender,
                  size: 30,
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    labels[22],
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: lavender,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (step == 0) ...[
              _line(Icons.mic_none, labels[17]),
              const SizedBox(height: 8),
              _line(Icons.subject, labels[18]),
              const SizedBox(height: 8),
              _line(Icons.check_circle_outline, labels[19]),
            ] else if (step == 1) ...[
              Center(
                child: Text(
                  Duration(
                    seconds: 168,
                  ).toString().split('.').first.substring(2),
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 62,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final h in [
                      12,
                      21,
                      34,
                      54,
                      26,
                      42,
                      61,
                      28,
                      48,
                      58,
                      22,
                      40,
                      16,
                      30,
                      49,
                      20,
                      10,
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Center(
                            child: Container(
                              height: h.toDouble(),
                              decoration: BoxDecoration(
                                color: lavender,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.stop_rounded,
                    color: violet,
                    size: 25,
                  ),
                ),
              ),
            ] else ...[
              _line(Icons.task_alt, labels[19]),
              const SizedBox(height: 8),
              _line(Icons.checklist, labels[20]),
              const SizedBox(height: 8),
              _line(Icons.picture_as_pdf_outlined, labels[21]),
            ],
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _line(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0x22ffffff),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0x33ffffff)),
    ),
    child: Row(
      children: [
        Icon(icon, color: const Color(0xffddd3ff)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
