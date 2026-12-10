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

const _copy = <String, List<String>>{
  'en': [
    'WELCOME TO MEETING NOTES',
    'Make every meeting count.',
    'Record conversations, review transcripts and keep important decisions in one organized workspace.',
    'CAPTURE WITH CONFIDENCE',
    'From conversation to clarity.',
    'Record with everyone’s permission. Prepare the speech model once, then transcribe on your device. You can also write notes manually.',
    'YOUR NOTES, YOUR CONTROL',
    'Keep the important things.',
    'Edit speakers and timestamps, mark action items and export your notes. Your meeting content stays on your device until you choose to share it.',
    'Skip',
    'Next',
    'Get started',
    'Back',
    'Language',
    'Could not save your choice. Please try again.',
    'Show introduction',
    'Step',
    'Recording',
    'Transcript',
    'Decisions',
    'Action items',
    'PDF export',
    'On-device workspace',
  ],
  'de': [
    'WILLKOMMEN BEI MEETING NOTES',
    'Machen Sie jedes Meeting wertvoll.',
    'Zeichnen Sie Gespräche auf, prüfen Sie Transkripte und sammeln Sie wichtige Entscheidungen an einem Ort.',
    'SICHER AUFZEICHNEN',
    'Vom Gespräch zur Klarheit.',
    'Nehmen Sie mit Zustimmung aller Beteiligten auf. Laden Sie das Sprachmodell einmal herunter und transkribieren Sie dann auf Ihrem Gerät. Sie können auch manuell Notizen schreiben.',
    'IHRE NOTIZEN, IHRE KONTROLLE',
    'Halten Sie das Wichtige fest.',
    'Bearbeiten Sie Sprecher und Zeitmarken, markieren Sie Aufgaben und exportieren Sie Ihre Notizen. Ihre Inhalte bleiben auf Ihrem Gerät, bis Sie sie teilen.',
    'Überspringen',
    'Weiter',
    'Loslegen',
    'Zurück',
    'Sprache',
    'Ihre Auswahl konnte nicht gespeichert werden. Bitte erneut versuchen.',
    'Einführung anzeigen',
    'Schritt',
    'Aufnahme',
    'Transkript',
    'Entscheidungen',
    'Aufgaben',
    'PDF-Export',
    'Lokaler Arbeitsbereich',
  ],
  'es': [
    'TE DAMOS LA BIENVENIDA A MEETING NOTES',
    'Haz que cada reunión cuente.',
    'Graba conversaciones, revisa transcripciones y reúne las decisiones importantes en un espacio organizado.',
    'GRABA CON CONFIANZA',
    'De la conversación a la claridad.',
    'Graba con el permiso de todos. Prepara el modelo de voz una vez y después transcribe en tu dispositivo. También puedes escribir notas manualmente.',
    'TUS NOTAS, TU CONTROL',
    'Conserva lo importante.',
    'Edita los nombres de los participantes y las marcas de tiempo, señala tareas y exporta tus notas. El contenido permanece en tu dispositivo hasta que decidas compartirlo.',
    'Omitir',
    'Siguiente',
    'Empezar',
    'Atrás',
    'Idioma',
    'No se pudo guardar tu elección. Inténtalo de nuevo.',
    'Ver introducción',
    'Paso',
    'Grabación',
    'Transcripción',
    'Decisiones',
    'Tareas',
    'Exportar PDF',
    'Espacio local',
  ],
  'fr': [
    'BIENVENUE DANS MEETING NOTES',
    'Donnez du sens à chaque réunion.',
    'Enregistrez les conversations, relisez les transcriptions et rassemblez les décisions importantes dans un espace organisé.',
    'ENREGISTREZ EN TOUTE CONFIANCE',
    'De la conversation à la clarté.',
    'Enregistrez avec l’accord de tous. Préparez le modèle vocal une fois, puis transcrivez sur votre appareil. Vous pouvez aussi rédiger des notes manuellement.',
    'VOS NOTES, VOTRE CONTRÔLE',
    'Gardez ce qui compte.',
    'Modifiez les intervenants et les horodatages, marquez les actions et exportez vos notes. Le contenu reste sur votre appareil jusqu’à ce que vous choisissiez de le partager.',
    'Passer',
    'Suivant',
    'Commencer',
    'Retour',
    'Langue',
    'Impossible d’enregistrer votre choix. Réessayez.',
    'Voir l’introduction',
    'Étape',
    'Enregistrement',
    'Transcription',
    'Décisions',
    'Actions',
    'Export PDF',
    'Espace local',
  ],
  'pt': [
    'BOAS-VINDAS AO MEETING NOTES',
    'Faça cada reunião valer a pena.',
    'Grave conversas, reveja transcrições e reúna decisões importantes num espaço organizado.',
    'GRAVE COM CONFIANÇA',
    'Da conversa à clareza.',
    'Grave com a autorização de todos. Prepare o modelo de voz uma vez e depois transcreva no seu dispositivo. Também pode escrever notas manualmente.',
    'AS SUAS NOTAS, O SEU CONTROLO',
    'Guarde o que importa.',
    'Edite os oradores e os tempos, assinale tarefas e exporte as notas. O conteúdo fica no seu dispositivo até decidir partilhá-lo.',
    'Ignorar',
    'Seguinte',
    'Começar',
    'Voltar',
    'Idioma',
    'Não foi possível guardar a sua escolha. Tente novamente.',
    'Ver introdução',
    'Passo',
    'Gravação',
    'Transcrição',
    'Decisões',
    'Tarefas',
    'Exportar PDF',
    'Espaço local',
  ],
};

List<String> _labels(BuildContext context) =>
    _copy[Localizations.localeOf(context).languageCode] ?? _copy['en']!;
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
        Text(
          s[_step * 3 + 1],
          style: theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.12,
            letterSpacing: -0.8,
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
                              'Meeting Notes',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: disabled ? null : _finish,
                            child: Text(s[9]),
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
                                            entry.value,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: disabled ? null : _language,
                                  hint: Text(s[13]),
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
                                OutlinedButton(
                                  onPressed: disabled
                                      ? null
                                      : () => setState(() => _step--),
                                  child: Text(s[12]),
                                ),
                                const SizedBox(width: 12),
                              ],
                              Expanded(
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
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                  '02:48',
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
