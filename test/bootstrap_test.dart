import 'package:flutter_test/flutter_test.dart';
import 'package:sangh/di/get_it.dart';
import 'package:sangh/main_dev.dart' as dev;
import 'package:sangh/main_prod.dart' as prod;
import 'package:sangh/main_staging.dart' as staging;
import 'package:sangh/presentation/screens/sign_in/email_screen.dart';

import 'helpers/fake_phone.dart';

void main() {
  setUp(setUpFakePhone);
  tearDown(getIt.reset);

  final entryPoints = {
    'dev': dev.main,
    'staging': staging.main,
    'prod': prod.main,
  };
  for (final MapEntry(key: flavor, value: main) in entryPoints.entries) {
    testWidgets('the $flavor app starts on sign-in', (tester) async {
      await main();
      await tester.pumpAndSettle();
      expect(find.byType(EmailScreen), findsOneWidget);
    });
  }
}
