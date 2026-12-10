import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'package:offline_meeting_transcriber/theme_selector/bloc/theme_mode_bloc.dart';

/// Displays a compact theme appearance selector.
///
/// The selector is intentionally constrained so that it can be safely used
/// inside a [ListTile.trailing] slot without consuming the title's width.
///
/// Requires a [ThemeModeBloc] to be available in the widget tree, usually
/// above [MaterialApp].
class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  static const double _selectorWidth = 152;
  static const double _menuWidth = 224;

  @override
  Widget build(BuildContext context) {
    final selectedThemeMode = context.select<ThemeModeBloc, ThemeMode>(
      (bloc) => bloc.state,
    );

    final option = _ThemeOptionData.fromThemeMode(
      context: context,
      themeMode: selectedThemeMode,
    );

    return SizedBox(
      width: _selectorWidth,
      child: PopupMenuButton<ThemeMode>(
        key: const Key('themeSelector_dropdown'),
        initialValue: selectedThemeMode,
        tooltip: option.label,
        position: PopupMenuPosition.under,
        constraints: const BoxConstraints.tightFor(
          width: _menuWidth,
        ),
        onSelected: (themeMode) {
          if (themeMode == selectedThemeMode) {
            return;
          }

          context.read<ThemeModeBloc>().add(
                ThemeModeChanged(themeMode),
              );
        },
        itemBuilder: (context) {
          return [
            _ThemePopupMenuItem(
              option: _ThemeOptionData.fromThemeMode(
                context: context,
                themeMode: ThemeMode.system,
              ),
              selectedThemeMode: selectedThemeMode,
              labelKey: const Key(
                'themeSelector_system_dropdownMenuItem',
              ),
            ),
            _ThemePopupMenuItem(
              option: _ThemeOptionData.fromThemeMode(
                context: context,
                themeMode: ThemeMode.light,
              ),
              selectedThemeMode: selectedThemeMode,
              labelKey: const Key(
                'themeSelector_light_dropdownMenuItem',
              ),
            ),
            _ThemePopupMenuItem(
              option: _ThemeOptionData.fromThemeMode(
                context: context,
                themeMode: ThemeMode.dark,
              ),
              selectedThemeMode: selectedThemeMode,
              labelKey: const Key(
                'themeSelector_dark_dropdownMenuItem',
              ),
            ),
          ];
        },
        child: _ThemeSelectorButton(option: option),
      ),
    );
  }
}

/// Displays the currently selected theme in a compact tonal control.
class _ThemeSelectorButton extends StatelessWidget {
  const _ThemeSelectorButton({
    required this.option,
  });

  final _ThemeOptionData option;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      label: option.label,
      child: Material(
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: null,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.xs,
              AppSpacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    option.icon,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xxs),
                Icon(
                  Icons.expand_more_rounded,
                  size: 20,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Displays one theme option inside the popup menu.
class _ThemePopupMenuItem extends PopupMenuItem<ThemeMode> {
  _ThemePopupMenuItem({
    required _ThemeOptionData option,
    required ThemeMode selectedThemeMode,
    required Key labelKey,
  }) : super(
          value: option.themeMode,
          child: _ThemeMenuOption(
            option: option,
            labelKey: labelKey,
            selected: option.themeMode == selectedThemeMode,
          ),
        );
}

/// Displays the content of one popup-menu option.
class _ThemeMenuOption extends StatelessWidget {
  const _ThemeMenuOption({
    required this.option,
    required this.labelKey,
    required this.selected,
  });

  final _ThemeOptionData option;
  final Key labelKey;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      selected: selected,
      child: Row(
        children: [
          AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 160),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: selected
                  ? colorScheme.primaryContainer
                  : colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              option.icon,
              size: 20,
              color: selected
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Text(
              option.label,
              key: labelKey,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: selected
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
                fontWeight: selected
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 160),
            child: selected
                ? Icon(
                    Icons.check_circle_rounded,
                    key: const ValueKey<String>('selectedTheme'),
                    size: 21,
                    color: colorScheme.primary,
                  )
                : const SizedBox(
                    key: ValueKey<String>('unselectedTheme'),
                    width: 21,
                    height: 21,
                  ),
          ),
        ],
      ),
    );
  }
}

/// Immutable presentation data for one theme option.
class _ThemeOptionData {
  const _ThemeOptionData({
    required this.themeMode,
    required this.label,
    required this.icon,
  });

  factory _ThemeOptionData.fromThemeMode({
    required BuildContext context,
    required ThemeMode themeMode,
  }) {
    final l10n = AppLocalizations.of(context);

    return switch (themeMode) {
      ThemeMode.system => _ThemeOptionData(
          themeMode: ThemeMode.system,
          label: l10n.systemOption,
          icon: Icons.brightness_auto_rounded,
        ),
      ThemeMode.light => _ThemeOptionData(
          themeMode: ThemeMode.light,
          label: l10n.lightModeOption,
          icon: Icons.light_mode_rounded,
        ),
      ThemeMode.dark => _ThemeOptionData(
          themeMode: ThemeMode.dark,
          label: l10n.darkModeOption,
          icon: Icons.dark_mode_rounded,
        ),
    };
  }

  final ThemeMode themeMode;
  final String label;
  final IconData icon;
}