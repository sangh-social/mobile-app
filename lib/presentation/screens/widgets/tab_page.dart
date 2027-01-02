import 'package:material_ui/material_ui.dart';
import 'package:sangh/presentation/screens/widgets/wordmark.dart';

/// Placeholder for a main tab: the wordmark and the tab's name. Each tab
/// replaces it when its feature is built.
class TabPage extends StatelessWidget {
  const TabPage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Wordmark(height: 32),
            Expanded(
              child: Center(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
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
