import 'package:material_ui/material_ui.dart';
import 'package:sangh/l10n/app_localizations.dart';

/// Blocks the app when its version is no longer supported. The store button comes
/// with the first store upload, when there is a page to open.
class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 12,
              children: [
                Text(
                  l10n.updateTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge,
                ),
                Text(
                  l10n.updateBody,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
