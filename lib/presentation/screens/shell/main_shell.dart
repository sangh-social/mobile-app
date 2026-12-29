import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/gen/assets.gen.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/screens/widgets/floating_nav_bar.dart';

/// The four main tabs, with the bar floating over them.
class MainShell extends StatelessWidget {
  const MainShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      // Content scrolls behind the bar. The Scaffold adds the bar's height to
      // the bottom padding the tabs see.
      extendBody: true,
      body: shell,
      bottomNavigationBar: FloatingNavBar(
        currentIndex: shell.currentIndex,
        // Tapping the open tab goes back to its first screen.
        onSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        items: [
          FloatingNavBarItem(icon: Assets.icons.feed, label: l10n.tabFeed),
          FloatingNavBarItem(icon: Assets.icons.groups, label: l10n.tabGroups),
          FloatingNavBarItem(icon: Assets.icons.search, label: l10n.tabSearch),
          FloatingNavBarItem(
            icon: Assets.icons.notifications,
            label: l10n.tabNotifications,
          ),
        ],
      ),
    );
  }
}
