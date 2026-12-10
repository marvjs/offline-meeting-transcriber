import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';

class UserProfileSubscribeBox extends StatelessWidget {
  const UserProfileSubscribeBox({
    required this.onSubscribePressed,
    super.key,
  });

  final VoidCallback onSubscribePressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xlg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.userProfileSubscribeBoxSubtitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: AppFontWeight.medium,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.userProfileSubscribeBoxMessage,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton.primary(
            key: const Key(
              'userProfileSubscribeBox_appButton',
            ),
            label: l10n.userProfileSubscribeNowButtonText,
            size: AppButtonSize.small,
            onPressed: onSubscribePressed,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}