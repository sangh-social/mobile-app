import 'package:material_ui/material_ui.dart';
import 'package:sangh/presentation/screens/widgets/wordmark.dart';

/// The layout of sign-in and onboarding: the wordmark, then [children]. It fills
/// the screen, so a [Spacer] pushes what follows to the bottom, and it scrolls
/// when the keyboard, a small phone or large text leaves too little space.
class FormPage extends StatelessWidget {
  const FormPage({required this.children, super.key});

  final List<Widget> children;

  /// For a field's `scrollPadding`: leaves the text and the button under the
  /// field in view above the keyboard.
  static const fieldScrollPadding = EdgeInsets.fromLTRB(20, 20, 20, 120);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Wordmark(width: 150),
                    ),
                    ...children,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
