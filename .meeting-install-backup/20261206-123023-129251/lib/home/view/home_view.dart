import 'package:app_ui/app_ui.dart';
import 'package:offline_meeting_transcriber/app/app.dart';
import 'package:offline_meeting_transcriber/home/cubit/home_cubit.dart';
import 'package:offline_meeting_transcriber/l10n/l10n.dart';
import 'package:offline_meeting_transcriber/subscriptions/widgets/subscribe_modal.dart';
import 'package:offline_meeting_transcriber/todos/view/todos_page.dart';
import 'package:offline_meeting_transcriber/user_profile/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_adaptive_scaffold/flutter_adaptive_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedTab = context.select(
      (HomeCubit cubit) => cubit.state.tabIndex,
    );

    // TODO: Replace with actual destinations
    final destinations = [
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: 'Home',
      ),
      const NavigationDestination(
        icon: Icon(Icons.search_outlined),
        selectedIcon: Icon(Icons.search),
        label: 'Search',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'Profile',
      ),
    ];

    // TODO: Replace with actual pages corresponding to the destinations
    final pages = <Widget>[TodosPage(), const SizedBox(), const SizedBox()];

    // Helper to resolve the logo based on theme brightness
    // final appLogo = Theme.of(context).brightness == Brightness.dark
    //     ? AppLogo.light()
    //     : AppLogo.dark();

    // 🎨 LOGO RESOLUTION
    // We resolve both the full horizontal logo and the icon-only logo
    // based on the current theme brightness.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fullLogo = isDark ? AppLogo.light() : AppLogo.dark();
    final iconLogo = isDark
        ? AppLogo.light(variant: AppLogoVariant.icon)
        : AppLogo.dark(variant: AppLogoVariant.icon);

    return MultiBlocListener(
      listeners: [
        BlocListener<AppBloc, AppState>(
          listenWhen: (previous, current) =>
              previous.showSubscribeOverlay != current.showSubscribeOverlay,
          listener: (context, state) {
            if (state.showSubscribeOverlay) {
              showAppModal<void>(
                context: context,
                builder: (context) => const SubscribeModal(),
                routeSettings: const RouteSettings(name: SubscribeModal.name),
              );
            }
          },
        ),

        BlocListener<HomeCubit, HomeState>(
          listener: (context, state) {
            FocusManager.instance.primaryFocus?.unfocus();
          },
        ),

        BlocListener<AppBloc, AppState>(
          listenWhen: (previous, current) =>
              previous.showBackupReminder != current.showBackupReminder,
          listener: (context, state) {
            if (state.showBackupReminder) {
              showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) => AlertDialog(
                  title: Text(l10n.backupReminderTitle),
                  content: Text(l10n.backupReminderMessage),
                  actions: [
                    TextButton(
                      onPressed: () {
                        context.read<AppBloc>().add(
                          const AppBackupReminderDismissed(),
                        );
                        Navigator.of(context).pop();
                      },
                      child: Text(l10n.backupReminderDismissButtonLabel),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        context.read<AppBloc>().add(
                          const AppBackupReminderDismissed(),
                        );
                        Navigator.of(context).pop();

                        // You can either trigger the backup here directly by calling DataBackupRepository,
                        // or navigate the user to the Profile Page where the button is.
                        Navigator.of(context).push(UserProfilePage.route());
                      },
                      child: Text(l10n.backupReminderGoToBackupButtonLabel),
                    ),
                  ],
                ),
              );
            }
          },
        ),
      ],
      child: AdaptiveScaffold(
        selectedIndex: selectedTab,
        transitionDuration: Duration.zero,
        onSelectedIndexChange: (index) {
          FocusManager.instance.primaryFocus?.unfocus();
          context.read<HomeCubit>().setTab(index);
        },

        destinations: destinations,
        appBarBreakpoint: Breakpoints.small,
        // 📱 SMALL BREAKPOINT (MOBILE)
        // Kept exactly as you had it. AdaptiveScaffold will only show this on mobile.
        appBar: AppBar(
          title: fullLogo,
          centerTitle: true,
          actions: const [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: OpenProfileButton(),
            ),
          ],
        ),

        // 💊 MEDIUM BREAKPOINT (TABLET)
        // Uses the collapsed side rail. We pad the logo so it sits neatly at the top.
        leadingUnextendedNavRail: Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.xlg,
          ),
          child: iconLogo,
        ),

        // 💻 LARGE BREAKPOINT (DESKTOP)
        // Uses the expanded side rail. We add left padding to visually align the
        // logo with the text labels of the destinations.
        leadingExtendedNavRail: Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.xlg,
            left: AppSpacing.lg,
          ),
          child: Align(alignment: Alignment.centerLeft, child: fullLogo),
        ),

        // 💊 + 💻 MEDIUM & LARGE TRAILING ACTIONS
        // Places the profile button below the nav items, pushed down safely
        // by a large gap (xxlg) to separate global actions from routing actions.
        trailingNavRail: const Padding(
          padding: EdgeInsets.only(top: AppSpacing.xxlg),
          child: OpenProfileButton(),
        ),

        smallBreakpoint: Breakpoints.small,
        mediumBreakpoint: Breakpoints.medium,
        largeBreakpoint: Breakpoints.large,

        body: (_) => Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: IndexedStack(index: selectedTab, children: pages),
            ),
          ],
        ),
      ),
    );
  }
}
