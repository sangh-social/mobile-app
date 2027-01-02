# App standards

Cross-cutting rules for how the Sangh Flutter app is built, tested and released. Agreed on 2026-12-29, before any code. The patterns follow [AutoSilentAppFlutter](https://github.com/rao-suraj/AutoSilentAppFlutter) wherever they fit.

This file replaces the Flutter sections of `docs/reference/technical-architecture.md` in the parent workspace. The backend rules the app relies on are in `monolith-backend/docs/engineering-standards.md`, called "backend topic N" here.

## 1. Structure

```text
lib/
  main_dev.dart  main_staging.dart  main_prod.dart
  data/
    repositories/          repository implementations
    data_source/           only for data saved on the phone
    utils/                 AppError, CallWithError, HTTP interceptors
  domain/
    repositories/          repository interfaces
    utils/                 enums and other shared types
  presentation/
    cubits/<feature>/      cubit and its states
    screens/<feature>/     screen and its widgets/
    screens/widgets/       widgets shared by several features
    router/                go_router routes and the redirect
    themes/                AppColors, AppThemes, extensions
  di/                      get_it and injectable
  gen/                     flutter_gen output
  l10n/                    ARB files
packages/sangh_api/        generated API client
```

| Part | Choice | Why | Not chosen |
| --- | --- | --- | --- |
| Folders | `data`, `domain`, `presentation`, `di`; grouped by feature inside | Known from AutoSilent | Feature-first folders |
| Path of a call | Screen → cubit → repository → generated API client | A changed endpoint is fixed in one repository; cubits are tested with fakes | Cubits or widgets calling the API |
| Between features | No restriction: the feed may open a group or profile screen | The app ships as one piece | Import checks as in the backend |
| Repositories | Interface in `domain`, `Impl` in `data` | Easy to fake | Concrete classes only |
| Data sources | Only for data saved on the phone; otherwise the repository calls the generated client directly | A remote data source would only pass calls along | One per repository |
| Dependency injection | get_it + injectable | Known; its environments fit the flavors | Manual registration (the fallback if generation gets slow) |

## 2. State

| Part | Choice | Why | Not chosen |
| --- | --- | --- | --- |
| Library | Cubit (`flutter_bloc`) with Equatable | Known from AutoSilent | Riverpod |
| States | A `sealed` base class; every field listed in `props` | The compiler catches an unhandled state | Open base class; freezed |
| Loaded data | The state holds the data itself | No `StreamBuilder` inside a `BlocConsumer` | A `Stream` in the state |
| Failed first load | Error state with a retry button | Nothing else to show | — |
| Failed action | The loaded data stays; the error shows as a snackbar | A failed delete must not blank the list | Error state replacing the data |
| Failed action on a form | The fields stay; the error shows as a line on the screen, clear of the buttons | A snackbar covers the button that tries again | A snackbar |
| Scope | One cubit per screen, created by the route; only the session cubit is app-wide | Sign-out drops the previous user's data | All cubits in `main.dart` |

## 3. Navigation

| Part | Choice | Why | Not chosen |
| --- | --- | --- | --- |
| Router | go_router with handwritten routes | Invite links and pushes open a path | Plain `Navigator`; generated routes |
| Access | One redirect chooses update screen, sign-in, onboarding or home | No screen can forget the check | Checks in each screen |
| Invite code | Saved on the phone until the user joins or declines | It must survive sign-up (AUTH-07) | — |

## 4. API client

| Part | Choice | Why | Not chosen |
| --- | --- | --- | --- |
| Client and models | Generated from the `api-spec` repo with openapi-generator (`dart-dio`), in `packages/sangh_api` | A contract change becomes a compile error, not a crash on a phone | Handwritten client and models |
| Spec version | Pinned to a tag; the tag must already be live on the production backend before an app release | Backend first, then app (backend topic 18) | Latest spec |
| Models in the app | Generated models used directly; an own model only when a screen needs a different shape | Less copying | A second model for everything |
| Unknown enum values | Read as "unknown", never a crash | The backend may add values (backend topic 11) | — |
| Headers | `X-App-Version` and `X-Platform` on every request | Minimum version check (backend topic 11) | — |

The serializer is `built_value`, with the generator's `enumUnknownDefaultCase`: an unknown value becomes `unknownDefaultOpenApi`, which a test proves. `dart-dio` leaves out `null` fields in requests, so the API never uses `null` in a PATCH: an empty string clears a text, and anything else has its own `DELETE`, such as `DELETE /me/photo` (backend topic 11).

**HTTP behaviour (dio)**

| Part | Choice | Why |
| --- | --- | --- |
| 401 `token_expired` | Refresh, then repeat the request; one refresh at a time, other requests wait | An old refresh token used late ends the session |
| 401 `unauthenticated` | Clear the session and show sign-in | The session is over |
| Refresh fails because of the network | Stay signed in and show a network error | Weak 4G must not sign anyone out |
| 426 `app_update_required` | Blocking update screen | Backend topic 11 |
| 429 | No automatic retry; show when to try again, from `Retry-After` | — |
| Automatic retries | GETs only, on network errors and 503. One exception: a refresh that got no answer is repeated once, at once | Repeating a write could do it twice; a refresh is safe to repeat for 60 seconds, and its lost answer would otherwise sign the user out |
| Creates | Where the spec asks for an `Idempotency-Key`: a UUID per user action, reused when that action is retried | No duplicate posts |
| Photos | Straight to S3 with a presigned POST, by a separate dio without our token | Backend topic 16; the old document's presigned PUT is out |

## 5. Generated code

| Code | Generated | When it runs |
| --- | --- | --- |
| API client and models | Yes | Only when the pinned spec changes |
| get_it registration (injectable) | Yes | When an injected class is added or changed |
| Asset names (flutter_gen) | Yes | When an asset is added |
| Translated text (Flutter `gen-l10n`) | Yes, built into Flutter, no `build_runner` | On build |
| Cubit states, routes | No | Never |

- The API client is its own package, so daily `build_runner` runs in the app do not process it.
- Generated files are committed, never edited by hand, and CI fails when they are out of date.

## 6. Errors, text and logging

| Part | Choice | Why | Not chosen |
| --- | --- | --- | --- |
| Result type | `Either<AppError, T>` through `CallWithError`, on every repository call that can fail | Known; no forgotten `try` | Exceptions reaching cubits |
| `AppError` | Type (network, api, storage, unknown), API `code`, `details`, request id | Enough to choose the text and fill field errors | — |
| What users see | Our own text, chosen by API `code`, with a general fallback | The server's message is only a developer aid (backend topic 4) | `e.toString()` or server text |
| Unexpected errors | Show the request id | A tester can quote it to find the log line | — |
| Language | English only; all text in ARB files from the first screen | Cheap now, slow to add later | Text inside widgets |
| Debugging | A dio logger in dev builds only: method, path, status, error code and request id. Never headers, bodies or query text | Generated code rarely needs opening | `print` |
| Crash reports | Firebase Crashlytics, off in dev | Backend topic 15 | Sentry |

Crash reports and logs never contain tokens, login codes, names, emails, or the text of posts, comments and messages.

## 7. Storage on the phone

| Part | Choice | Why | Not chosen |
| --- | --- | --- | --- |
| Tokens | `flutter_secure_storage`; nothing in the app is in Android backups or copied to a new phone | Encrypted by the phone | Shared preferences |
| First launch | Clear secure storage | The iOS keychain can survive an uninstall | — |
| Small settings | `shared_preferences` | Known | — |
| Offline, Phase 1 | Nothing saved | Nothing worth saving yet | — |
| Offline, Phase 3 | Last feed page and group list; offline banner; writes disabled offline | Opens usefully without internet | Full offline mode |
| Database | Chosen in Phase 3 | floor's last release was in May 2024 | floor now |
| Sign-out | Deletes tokens and all saved user data | Shared phones | — |

## 8. Look

| Part | Choice | Why | Not chosen |
| --- | --- | --- | --- |
| Colours | `AppColors` and `AppThemes`, from the "Sangh app UI" design: one brand colour, no yellow | One source | Colours written in widgets |
| Maroon in dark mode | `primary` is only a fill with white on top; `ColorScheme.emphasis` is used for anything drawn on the background | `#550000` on the dark background is about 1.3:1 | A lighter maroon in dark mode |
| Success and warning | `SanghStatusColors` theme extension | Not part of `ColorScheme` | — |
| Light and dark | `ThemeMode.system` | Built into Flutter | `theme_provider` |
| Fonts | Poppins (400, 500, 600), bundled in the app | No download on first launch | Fetching with `google_fonts` |
| Images and icons | flutter_gen, flutter_svg | Typos fail to compile | Path strings |

## 9. Testing

| Kind | What | Tools |
| --- | --- | --- |
| Unit | Cubits with fake repositories; repositories with a fake API client; HTTP behaviour from section 4 | `flutter_test`, bloc_test, mocktail |
| Widget | Screens with fake cubits: loading, loaded, error | `flutter_test` |
| Golden | A few key screens, light and dark, compared on CI's Linux only | `flutter_test` |
| End to end | One email sign-in on an Android emulator | `integration_test` |

No coverage gate. A flaky test is a bug: fix it or delete it.

## 10. Environments and tools

| | dev | staging | prod |
| --- | --- | --- | --- |
| App id | `com.sanghsocial.app.dev` | `com.sanghsocial.app.staging` | `com.sanghsocial.app` |
| Name and icon | Marked dev | Marked staging | Sangh |
| Backend | `localhost:8080` | `api.staging.<domain>` | `api.<domain>` |
| Firebase | None | `sangh-staging` | `sangh-prod` |

| Part | Choice | Why | Not chosen |
| --- | --- | --- | --- |
| Flavors | Three separate apps | All fit on one phone | One app with a switch |
| Phone to local backend | USB and `adb reverse tcp:8080 tcp:8080` | No LAN addresses | — |
| Flutter version | Pinned with fvm, starting at 3.50.4; CI uses the same | Same result everywhere | Unpinned |
| Oldest phones | Android 8.0 (API 26), iOS 15 | NFR-03 | — |
| Checks | `dart format`, `flutter analyze` with `flutter_lints`, tests, generated code current, gitleaks; all in `make check` | CI runs the same command | — |
| Secrets | None in the app or repo; signing keys only in GitHub secrets | Anything inside an app can be read | — |

## 11. Builds and release

| Part | Choice | Why | Not chosen |
| --- | --- | --- | --- |
| Branches | Feature → `staging` (squash) → `main` (merge commit), Conventional Commits | Same as the backend | Release tags (the old document) |
| Merge to `staging` | Staging build to Play internal testing and TestFlight | Testers get every change | — |
| Merge to `main` | Production build uploaded; sent to users by hand in the store console | A bad app release can't be rolled back | Automatic release |
| iOS builds | GitHub's macOS runners, then TestFlight | Free for public repos; the development machine runs Linux | Building on a friend's Mac |
| iOS bugs that need Xcode | A friend's Mac | Rare | Buying a Mac |
| Version | `X.Y.Z` plus a build number that always goes up, set by CI | Stores refuse a repeated number | By hand |
| Updates | `GET /app-config` at start: dismissible notice below latest, blocking screen below minimum | Backend topic 11 | — |

An iPhone running one of these builds cannot reach the development machine, so iPhone testing needs the staging backend (task B12).

## 12. Accounts and devices

Accounts are set up when a task needs them, not before. Until then, builds are installed on an Android phone over USB, and CI builds iOS without signing to catch build errors.

| Item | Choice | Set up when |
| --- | --- | --- |
| App id | `com.sanghsocial.app`. Permanent once published; it does not depend on which domain is bought | A1 |
| Firebase | `sangh-staging` and `sangh-prod` | The first task that uses it (crash reports or pushes) |
| Google sign-in client ids | One set per flavor | A4 |
| Apple Developer Program | To be bought | A4: Apple sign-in and TestFlight need it |
| iPhone | A friend's, iOS 15 or later, with builds installed through TestFlight | A4 |
| Play account | Personal. A new one needs 12 testers opted in for 14 days in a row before production | The first Play upload, at the latest before the closed beta |

Uploads to Play and TestFlight (section 11) start once their accounts exist.
