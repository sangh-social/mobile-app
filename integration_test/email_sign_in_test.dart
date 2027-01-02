import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/main_dev.dart' as app;
import 'package:sangh/presentation/screens/feed/feed_screen.dart';
import 'package:sangh/presentation/screens/onboarding/widgets/details_form.dart';
import 'package:sangh/presentation/screens/sign_in/code_screen.dart';
import 'package:sangh/presentation/screens/sign_in/email_screen.dart';

// The backend's review account: REVIEW_ACCOUNT_EMAIL and REVIEW_ACCOUNT_CODE in its
// .env. It signs in with a fixed code and gets no email.
const _email = 'review@example.com';
const _code = '246810';

/// A new user signs up against a real backend with an empty database. Run it with
/// `make e2e`; the `e2e` job in CI shows how to start the backend.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a new user gets from their email to the empty feed', (
    tester,
  ) async {
    /// `pumpAndSettle` does not wait for the network, and never ends while
    /// something spins.
    Future<void> waitFor(Finder finder) async {
      final giveUp = DateTime.now().add(const Duration(seconds: 30));
      while (finder.evaluate().isEmpty) {
        if (DateTime.now().isAfter(giveUp)) fail('never appeared: $finder');
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(milliseconds: 500)); // the transition
    }

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(finder);
    }

    await app.main();
    await waitFor(find.byType(EmailScreen));
    await tester.enterText(find.byType(TextField), _email);
    await tap(find.byType(FilledButton));

    await waitFor(find.byType(CodeScreen));
    await tester.enterText(find.byType(TextField), _code);

    await waitFor(find.byType(DetailsForm));
    await tester.enterText(find.byType(TextField).first, 'Asha Rao');
    await tester.enterText(find.byType(TextField).last, 'asha.rao');
    await waitFor(find.textContaining('is available'));
    await tap(find.text("I'm 18 or older"));
    await tester.pump();
    await tap(find.byType(FilledButton));

    await waitFor(find.byType(FeedScreen));
  });
}
