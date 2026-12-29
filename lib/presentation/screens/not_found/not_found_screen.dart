import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/router/app_routes.dart';

/// Shown when a link opens a path the app does not have.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 20,
              children: [
                Text(
                  l10n.notFoundTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                FilledButton(
                  onPressed: () => context.go(AppRoutes.feed),
                  child: Text(l10n.notFoundAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
