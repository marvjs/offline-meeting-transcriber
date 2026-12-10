import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'strings.dart';

/// Browser-only development mode. Never enables native SDK calls on web.
const meetingMobilePreview =
    kIsWeb &&
    kDebugMode &&
    bool.fromEnvironment('USE_FAKE_PURCHASE_CLIENT') &&
    bool.fromEnvironment('MEETING_MOBILE_PREVIEW', defaultValue: true);

String meetingText(BuildContext context, String key) {
  if (meetingMobilePreview) {
    final l = meetingLocalization(Localizations.localeOf(context));
    final label = switch (key) {
      'previewMode' => l.meetingDevPreviewMode,
      'previewAd' => l.meetingDevPreviewAd,
      'previewAdHint' => l.meetingDevPreviewAdHint,
      'previewToggle' => l.meetingDevPreviewToggle,
      'previewManage' => l.meetingDevPreviewManage,
      'purchaseHint' => l.meetingDevPurchaseHint,
      'modelHint' => l.meetingDevModelHint,
      'recordHint' => l.meetingDevRecordHint,
      'play' => l.meetingDevPlay,
      'audio' => l.meetingDevAudio,
      'previewRestore' => l.meetingDevPreviewRestore,
      'sampleTranscript' => l.meetingDevSampleTranscript,
      _ => null,
    };
    if (label != null) return label;
  }
  return tr(context, key);
}

String previewTranscript(String language) =>
    meetingCurrentLocalization().meetingSimulationResult;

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
