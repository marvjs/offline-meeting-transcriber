
import 'package:app_ui/app_ui.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'package:offline_meeting_transcriber/terms_of_service/widgets/terms_of_service_body.dart';
import 'package:flutter/material.dart';

class TermsOfServiceModal extends StatelessWidget {
  const TermsOfServiceModal({super.key});

  @override
  Widget build(BuildContext context) {
    return const FractionallySizedBox(
      heightFactor: 0.9,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TermsOfServiceModalHeader(),
              TermsOfServiceBody(
                contentPadding: EdgeInsets.only(
                  right: AppSpacing.xlg + AppSpacing.sm,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@visibleForTesting
class TermsOfServiceModalHeader extends StatelessWidget {
  const TermsOfServiceModalHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Text(
              l10n.termsOfServiceModalTitle,
              style: theme.textTheme.displaySmall,
            ),
          ),
          IconButton(
            key: const Key('termsOfServiceModal_closeModal_iconButton'),
            constraints: const BoxConstraints.tightFor(width: 24, height: 36),
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}
