
import 'package:app_ui/app_ui.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'package:flutter/material.dart';


// TODO: Update NavDrawerSections to match design when available. This is a placeholder implementation to demonstrate how to implement sections in the drawer, and to be
class NavDrawerSections extends StatelessWidget {
  const NavDrawerSections({super.key});

  @override
  Widget build(BuildContext context) {
    // final categories =
    //     context.select((CategoriesBloc bloc) => bloc.state.categories) ?? [];

    // final selectedCategory =
    //     context.select((CategoriesBloc bloc) => bloc.state.selectedCategory);

    return Column(
      children: [
        const NavDrawerSectionsTitle(),
        ...[
          // for (final category in categories)
          //   NavDrawerSectionItem(
          //     key: ValueKey(category),
          //     title: toBeginningOfSentenceCase(category.name) ?? '',
          //     selected: category == selectedCategory,
          //     onTap: () {
          //       Scaffold.of(context).closeDrawer();
          //       context.read<HomeCubit>().setTab(0);
          //       context
          //           .read<CategoriesBloc>()
          //           .add(CategorySelected(category: category));
          //     },
          //   ),
        ],
      ],
    );
  }
}

@visibleForTesting
class NavDrawerSectionsTitle extends StatelessWidget {
  const NavDrawerSectionsTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg + AppSpacing.xxs,
        ),
        child: Text(
           l10n.meetingLibrary ,//l10n.navigationDrawerSectionsTitle,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colorScheme.primaryContainer,
              ),
        ),
      ),
    );
  }
}

/// A navigation item displayed inside the application drawer.
///
/// Its selected and unselected appearance is derived from the active theme.
@visibleForTesting
class NavDrawerSectionItem extends StatelessWidget {
  /// Creates a navigation drawer section item.
  const NavDrawerSectionItem({
    required this.title,
    this.onTap,
    this.leading,
    this.selected = false,
    super.key,
  });

  /// The item's visible label.
  final String title;

  /// An optional widget displayed before [title].
  final Widget? leading;

  /// Whether this item represents the currently selected destination.
  final bool selected;

  /// Called when the item is tapped.
  ///
  /// When null, the item is disabled.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      selected: selected,
      enabled: onTap != null,
      onTap: onTap,
      leading: leading,
      title: Text(title),
      visualDensity: const VisualDensity(
        vertical: VisualDensity.minimumDensity,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      horizontalTitleGap: AppSpacing.md,
      minLeadingWidth: AppSpacing.xlg,
      shape: const StadiumBorder(),
    );
  }
}