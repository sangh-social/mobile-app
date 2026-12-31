import 'package:flutter_test/flutter_test.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/l10n/app_localizations_en.dart';
import 'package:sangh/presentation/utils/error_text.dart';

void main() {
  String text(AppError error) => errorText(AppLocalizationsEn(), error);
  String wait(Duration? wait) =>
      text(AppError(ErrorType.api, code: 'rate_limited', retryAfter: wait));

  test('a rate limit says when to try again, never too early', () {
    expect(wait(null), endsWith('Try again later.'));
    expect(wait(const Duration(seconds: 1)), endsWith('in 1 second.'));
    expect(wait(const Duration(seconds: 60)), endsWith('in 60 seconds.'));
    expect(wait(const Duration(seconds: 61)), endsWith('in 2 minutes.'));
    expect(wait(const Duration(seconds: 3600)), endsWith('in 60 minutes.'));
    expect(wait(const Duration(seconds: 3601)), endsWith('in 2 hours.'));
  });

  test('an unexpected error shows its request id', () {
    expect(
      text(const AppError(ErrorType.api, code: 'internal', requestId: 'abc')),
      contains('Error ID: abc'),
    );
    expect(
      text(const AppError(ErrorType.unknown)),
      isNot(contains('Error ID')),
    );
  });

  test('a network error mentions the connection', () {
    expect(text(const AppError(ErrorType.network)), contains('internet'));
  });
}
