# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Flutter app for Sangh, Android and iOS. Work follows `../monolith-backend/docs/tasks.md` (the A tasks), one task per session: read its "How each task runs" section first, agree the approach before writing code, and stay inside the task's scope.

`docs/app-standards.md` is binding. The product documents are in `../docs/` in the parent workspace, not in this repo.

## Commands

- `make check`: everything the CI `check` job runs. It must pass before a commit.
- `make run`: the dev app on the connected phone
- `make gen`: after changing an injected class, an asset or `lib/l10n/app_en.arb`. Commit the result; never edit it by hand.
- `make api V=vX.Y.Z`: move to another release of the API spec and rebuild `packages/sangh_api`. Only its `lib/` is generated; never edit that by hand.
- `make test`, `fvm flutter test test/router/app_router_test.dart`
- `make goldens`: redraws the pictures in `test/goldens/images`. Look at them before committing.
- `make e2e`: the sign-up test on an emulator. CI runs it against a real backend; the `e2e` job shows how to start one.
- `make lint`, `make fmt`

Always use `fvm flutter` and `fvm dart`, so the version in `.fvmrc` is used.

## Flavors

`dev`, `staging` and `prod` are three separate apps. A build needs both the flavor and its entry file: `fvm flutter build apk --flavor staging -t lib/main_staging.dart`.

- Android: `android/app/build.gradle.kts`
- iOS: one scheme per flavor, and the configurations `Debug-dev`, `Profile-dev`, `Release-dev` and so on. The project is edited without Xcode; CI is the check that it builds.

## Easy to get wrong

- `colorScheme.primary` is maroon in dark mode too, and cannot be seen on the dark background. Use it only as a fill; draw on the background with `colorScheme.emphasis`.
- `colorScheme.error` is about 3.9:1 on white: fine for icons and borders, too weak for small text.

- The interceptor order in `lib/data/utils/api_client.dart` matters, and the refresh call must use its own dio, without `AuthInterceptor`.
- Never print or log a request or response body, an `AppError.cause` or `Tokens`. They hold personal data.
- Emails, names and login codes are personal data too: a cubit state that holds one sets `stringify` to false.
- Tests that touch storage or the app version call `setUpFakePhone()`; tests of HTTP behaviour use `FakeServer`, so the real interceptors run.

## Git

- Branch from `staging`; squash-merge the pull request into `staging`.
- `staging` to `main` is a release and uses a merge commit, never a squash.
- Conventional Commits: `feat(feed): …`, `fix(router): …`.
