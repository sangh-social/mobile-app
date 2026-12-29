import 'package:material_ui/material_ui.dart';
import 'package:sangh/gen/assets.gen.dart';
import 'package:sangh/l10n/app_localizations.dart';
import 'package:sangh/presentation/themes/extensions.dart';

/// Placeholder for a main tab: the wordmark and the tab's name. Each tab
/// replaces it when its feature is built.
class TabPage extends StatelessWidget {
  const TabPage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Assets.images.wordmark.svg(
              height: 32,
              semanticsLabel: AppLocalizations.of(context).appName,
              colorFilter: ColorFilter.mode(
                theme.colorScheme.emphasis,
                BlendMode.srcIn,
              ),
            ),
            Expanded(
              child: Center(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
