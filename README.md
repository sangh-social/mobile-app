# Sangh mobile app

The Flutter app (Android and iOS) for Sangh, a group-first social app. It is at an early stage: you can sign in with an emailed code and set up your profile, and then see an empty feed.

## Start

You need [fvm](https://fvm.app), the Android SDK, JDK 17, Go, Docker and Make. fvm downloads the exact Flutter version the project uses. Go is only used to install the git hooks.

```sh
make setup   # Flutter, packages and git hooks, once
make run     # the dev app on a phone connected over USB
make check   # what CI checks, apart from the Android and iOS builds
```

Run `make` to list every command.

## Read more

- [App standards](docs/app-standards.md): how the app is built, tested and released
- [Security](SECURITY.md): how to report a problem
