import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'strings.dart';

/// Browser-only development mode. Never enables native SDK calls on web.
const meetingMobilePreview =
    kIsWeb &&
    kDebugMode &&
    bool.fromEnvironment('USE_FAKE_PURCHASE_CLIENT') &&
    bool.fromEnvironment('MEETING_MOBILE_PREVIEW', defaultValue: true);

const _labels = <String, Map<String, String>>{
  'en': {
    'previewMode': 'Mobile preview · simulated services',
    'previewAd': 'TEST BANNER · AdMob placement',
    'previewAdHint': 'No live ad request',
    'previewToggle': 'Show test banner',
    'previewManage': 'Test mode: no real subscription to manage.',
    'purchaseHint': 'Simulated store. No payment or real subscription.',
    'modelHint':
        'Preview only: model preparation and transcription are simulated. No download or microphone access.',
    'recordHint': 'Simulated recording. No microphone access.',
    'play': 'Simulate playback',
    'audio': 'Save sample WAV (test)',
    'previewRestore': 'Simulate restore purchases',
    'sampleTranscript':
        '[TEST] We agreed to review the project progress and confirm the next steps.',
  },
  'de': {
    'previewMode': 'Mobile Vorschau · simulierte Dienste',
    'previewAd': 'TESTBANNER · AdMob-Platzierung',
    'previewAdHint': 'Keine echte Anzeigenanfrage',
    'previewToggle': 'Testbanner anzeigen',
    'previewManage': 'Testmodus: kein echtes Abonnement vorhanden.',
    'purchaseHint': 'Simulierter Store. Keine Zahlung oder echtes Abonnement.',
    'modelHint':
        'Nur Vorschau: Modell und Transkription werden simuliert. Kein Download oder Mikrofonzugriff.',
    'recordHint': 'Simulierte Aufnahme. Kein Mikrofonzugriff.',
    'play': 'Wiedergabe simulieren',
    'audio': 'Beispiel-WAV speichern (Test)',
    'previewRestore': 'Käufe wiederherstellen simulieren',
    'sampleTranscript':
        '[TEST] Wir vereinbarten, den Projektfortschritt zu prüfen und die nächsten Schritte zu bestätigen.',
  },
  'es': {
    'previewMode': 'Vista móvil · servicios simulados',
    'previewAd': 'BANNER DE PRUEBA · ubicación AdMob',
    'previewAdHint': 'Sin solicitudes de anuncios reales',
    'previewToggle': 'Mostrar banner de prueba',
    'previewManage': 'Modo de prueba: no hay suscripción real que gestionar.',
    'purchaseHint': 'Tienda simulada. Sin pagos ni suscripciones reales.',
    'modelHint':
        'Solo vista previa: se simulan el modelo y la transcripción. Sin descarga ni acceso al micrófono.',
    'recordHint': 'Grabación simulada. Sin acceso al micrófono.',
    'play': 'Simular reproducción',
    'audio': 'Guardar WAV de muestra (prueba)',
    'previewRestore': 'Simular restauración de compras',
    'sampleTranscript':
        '[PRUEBA] Acordamos revisar el avance del proyecto y confirmar los próximos pasos.',
  },
  'fr': {
    'previewMode': 'Aperçu mobile · services simulés',
    'previewAd': 'BANNIÈRE TEST · emplacement AdMob',
    'previewAdHint': 'Aucune demande publicitaire réelle',
    'previewToggle': 'Afficher la bannière test',
    'previewManage': 'Mode test : aucun abonnement réel à gérer.',
    'purchaseHint': 'Boutique simulée. Aucun paiement ni abonnement réel.',
    'modelHint':
        'Aperçu uniquement : modèle et transcription simulés. Aucun téléchargement ni accès au microphone.',
    'recordHint': 'Enregistrement simulé. Aucun accès au microphone.',
    'play': 'Simuler la lecture',
    'audio': 'Enregistrer un WAV exemple (test)',
    'previewRestore': 'Simuler la restauration des achats',
    'sampleTranscript':
        '[TEST] Nous avons convenu de vérifier les progrès du projet et de confirmer les prochaines étapes.',
  },
  'pt': {
    'previewMode': 'Prévia móvel · serviços simulados',
    'previewAd': 'BANNER DE TESTE · posição AdMob',
    'previewAdHint': 'Sem pedidos de anúncios reais',
    'previewToggle': 'Mostrar banner de teste',
    'previewManage': 'Modo de teste: não existe assinatura real para gerir.',
    'purchaseHint': 'Loja simulada. Sem pagamentos ou assinaturas reais.',
    'modelHint':
        'Apenas prévia: modelo e transcrição simulados. Sem transferência ou acesso ao microfone.',
    'recordHint': 'Gravação simulada. Sem acesso ao microfone.',
    'play': 'Simular reprodução',
    'audio': 'Guardar WAV de exemplo (teste)',
    'previewRestore': 'Simular restauro de compras',
    'sampleTranscript':
        '[TESTE] Concordámos em rever o progresso do projeto e confirmar os próximos passos.',
  },
};
String meetingText(BuildContext context, String key) {
  if (meetingMobilePreview) {
    final labels =
        _labels[Localizations.localeOf(context).languageCode] ?? _labels['en']!;
    final label = labels[key];
    if (label != null) return label;
  }
  return tr(context, key);
}

String previewTranscript(String language) =>
    (_labels[language] ?? _labels['en']!)['sampleTranscript']!;

class MeetingPreviewBanner extends StatelessWidget {
  const MeetingPreviewBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - 16)
              .clamp(0.0, 900.0)
              .toDouble();
          if (width < 200) return const SizedBox.shrink();
          final height = width >= 600 ? 90.0 : 60.0;
          return Center(
            child: SizedBox(
              width: width,
              height: height,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  border: Border.all(color: scheme.outlineVariant),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.ad_units_outlined, color: scheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meetingText(context, 'previewAd'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              meetingText(context, 'previewAdHint'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.science_outlined,
                        color: scheme.onSurfaceVariant,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
