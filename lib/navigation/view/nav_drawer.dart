import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_meeting_transcriber/app/bloc/app_bloc.dart';
import 'package:offline_meeting_transcriber/navigation/widgets/nav_drawer_sections.dart';
import 'package:offline_meeting_transcriber/navigation/widgets/nav_drawer_subscribe.dart';

/// {@template nav_drawer}
/// The application's primary navigation drawer.
///
/// The drawer displays the application identity, navigation sections,
/// and subscription call-to-action when the user is not subscribed.
/// {@endtemplate}
class NavDrawer extends StatelessWidget {
  /// {@macro nav_drawer}
  const NavDrawer({
    super.key,
  });

  static const double _contentPadding = AppSpacing.lg;

  @override
  Widget build(BuildContext context) {
    final isUserSubscribed = context.select(
      (AppBloc bloc) => bloc.state.isUserSubscribed,
    );

    return Drawer(
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.only(
          topEnd: Radius.circular(AppSpacing.lg),
          bottomEnd: Radius.circular(AppSpacing.lg),
        ),
      ),
      child: SafeArea(
        child: ListView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xlg,
          ),
          children: [
            const _NavDrawerHeader(),
            const _NavDrawerDivider(),
            const NavDrawerSections(),
            if (!isUserSubscribed) ...[
              const _NavDrawerDivider(),
              const NavDrawerSubscribe(),
            ],
          ],
        ),
      ),
    );
  }
}

/// Displays the application identity at the top of the navigation drawer.
class _NavDrawerHeader extends StatelessWidget {
  const _NavDrawerHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: NavDrawer._contentPadding,
        vertical: NavDrawer._contentPadding + AppSpacing.xxs,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppLogo.light(),
      ),
    );
  }
}

/// Separates distinct groups of navigation drawer content.
class _NavDrawerDivider extends StatelessWidget {
  const _NavDrawerDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider();
  }
}