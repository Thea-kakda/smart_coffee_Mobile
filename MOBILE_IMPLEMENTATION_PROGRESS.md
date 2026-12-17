# Mobile Implementation Progress — Phase 1A

**Status:** Phase 1A.1 foundations recovered and debug APK build gate passed;
Phase 1A.2 customer public UI slice implemented and verified. Phase 1B remains
blocked pending session-contract approval.

## Scope

This phase stabilizes the existing tracked Flutter scaffold and adds only the
initialization, configuration, routing, API-envelope, localization, theme, safe
logging, and session-contract foundations. Authentication, token/cookie storage,
backend calls, and commerce features are not implemented.

## Scaffold and baseline

- The target was an existing Git-tracked Flutter counter scaffold, not an empty
  directory. Its tracked worktree was clean before implementation.
- No backup was required because the scaffold is Git-tracked.
- Flutter 3.29.0 and Dart 3.7.0 match the requested SDK line.
- Baseline format, analysis, widget test, and dependency resolution passed.
- Baseline APK build failed under the original Gradle 9.7.1 wrapper while
  compiling Flutter's Gradle plugin: `unable to resolve class groovy.xml.QName`.
- The wrapper was aligned to Gradle 8.9 for existing AGP 8.7.0; AGP and Kotlin
  versions were not changed. The follow-up build is blocked by the available JDK;
  details are in `MOBILE_BLOCKER_REGISTER.md`.
- The existing scaffold is tracked, so no backup was required. `FILELIST.txt` and
  `MANIFEST.sha256` inventory the final project files and checksums.

## Dependency decisions

- `go_router` 14.8.1: root/diagnostics routing and safe unknown-route handling.
- `flutter_localizations` (SDK) and `intl` 0.19.0: generated English/Khmer UI.
- No HTTP client: no network call or endpoint client is in Phase 1A.
- No Riverpod: there is no reactive feature state or live object graph to inject;
  the repository decision remains undecided and the session contracts are pure.
- No JSON generator: the small typed envelopes are explicitly parsed and tested.

## Final verification

- `flutter pub get`: passed; locked `go_router` 14.8.1 and `intl` 0.19.0.
- `dart format --output=none --set-exit-if-changed .`: passed, no changes.
- `flutter analyze`: passed, no issues.
- `flutter test`: passed, 34 tests, zero failures.
- `flutter build apk --debug`: blocked, exit code 1. Gradle 8.9's embedded Kotlin
  parser rejects the Flutter-selected JDK version `25.0.4.1`.
- Build warnings observed: Flutter warns Android x86 targets will be removed in a
  later stable release; Gradle reports restricted `System.load` access on the
  installed Java runtime.
- `flutter doctor -v`: Flutter/Dart confirmed; Android command-line tools missing
  and license status unknown.
- `flutter devices`: Windows, Chrome, Edge only; no Android device/emulator.
- No APK was produced at `build/app/outputs/flutter-apk/app-debug.apk`; no APK
  size or SHA-256 is available. No device smoke test or iOS build is claimed.

## Phase 1B handoff

Before session implementation, verify the backend's actual session contract and
obtain the required architecture approval. The Phase 1A session types do not
persist credentials and must not be interpreted as authentication behavior.

## Phase 1A.1 Recovery — 2026-12-16

**Status:** IMPLEMENTED; debug APK build gate passed.

- Current baseline was branch `main`, HEAD `a9b47ce744e0a35161e30e0ee66846881c62d7ad`; the worktree was clean before this slice. This differs from the historical `5f9b7ba3eb5c7ec9d3bde86a745e695d74ac210a` supplied in the task.
- A timestamped backup and 116-file SHA-256 baseline were saved outside the repository at `E:\cafe\_backups\smart_coffee_mobile_phase1a1_20261216-125806`.
- The baseline `lib/main.dart` ran a separate Hello demo despite the Phase 1A bootstrap being present. It now delegates to `bootstrap()`.
- The stale counter widget test now exercises the real app entry point. The six Phase 1A test files remain present. A focused API test also verifies that HTTP 403 stays distinct from a bare HTTP 401.
- The initial APK attempt reproduced the Gradle 9.7.1 failure: Flutter's Gradle plugin could not resolve `groovy.xml.QName`. The wrapper is now Gradle 8.9; AGP 8.7.0 and Kotlin 1.8.22 remain unchanged.
- `flutter pub get`, `flutter gen-l10n`, formatting check, and `flutter analyze` passed. `flutter test` passed all 36 tests. The earlier 34-test result is historical and does not describe this final test run.
- `flutter build apk --debug` passed. Artifact: `build\app\outputs\flutter-apk\app-debug.apk`; 89,293,417 bytes; SHA-256 `534c21d47295d26c303e8a77f7e8c514d2a5b7b3f67864b70cb776f7a644228e`.
- Flutter's verbose build selected Android Studio JDK 25.0.4.1 and produced the APK successfully. The Flutter build emitted the Android x86-target deprecation warning. A separate direct `gradlew --version` check used PATH JDK 26.0.1 and emitted a restricted `System.load` warning.
- Flutter doctor reports Android command-line tools missing and Android license status unknown. API 35, build-tools 36.0.0, and NDK 26.3.11579264 are present. No Android emulator/device is connected. No JDK or SDK component was installed.
- The previous `FILELIST.txt` and `MANIFEST.sha256` were stale; they were regenerated after these changes and verified against the current files.
- This slice does not implement authentication, credential persistence, refresh cookies, backend calls, or commerce flows.

## Phase 1A.2 Customer Public UI — 2026-12-17

**Status:** IMPLEMENTED; format, static analysis, tests, and debug APK build passed. No authenticated flow is connected.

- Baseline is branch `main`, HEAD `a9b47ce744e0a35161e30e0ee66846881c62d7ad`, with existing uncommitted Copilot work preserved. A pre-task backup of 274 files was saved at `E:\cafe\_backups\smart_coffee_mobile_public_ui_20261217-135652` with manifest SHA-256 `2f31577c2de18c6a201d36fca2461ae150b033300cb19845c691db14faa23f5e`.
- Added the approved public UI slice: branded splash/initialization, three-page onboarding, Login, and Registration screens in English and Khmer, plus shared branding and auth feedback components.
- Routing covers initialization, onboarding, login, registration, back navigation, and safe unknown-route handling. Onboarding "Get started" opens Login; Login and Registration link to each other; no route opens an authenticated Home screen.
- Forms perform client-side validation only. Registration mirrors verified backend limits: full name max 150, valid email max 320, password 10–128, matching confirmation, and preferred language restricted to supported values. No backend request, credential persistence, token/cookie storage, OTP, or password-reset flow was added.
- Valid login/registration submissions show explicit "not connected" feedback and never claim success or navigate to authenticated screens.
- `flutter pub get`, `flutter gen-l10n`, `dart format --output=none --set-exit-if-changed .`, and `flutter analyze` passed. `flutter test` passed all 66 tests after adding focused validation, navigation, small-viewport, and large-text checks.
- `flutter build apk --debug` passed with Gradle wrapper 8.9, AGP 8.7.0, and Kotlin 1.8.22. Artifact: `build\app\outputs\flutter-apk\app-debug.apk`; 104,516,053 bytes; SHA-256 `72cfd00dea26d4b008c9142e4d76fa34b3372ca9d10dd446e4fe38ba0388c42a`.
- Build emitted the Flutter Android x86-target deprecation warning. Direct `gradlew --version` used PATH Oracle JDK 26.0.1 and emitted the restricted `System.load` warning; Flutter's build completed successfully. Flutter 3.29.0 / Dart 3.7.0 remains the toolchain.
- Android/iOS source configuration was inspected: application/bundle ID `com.smartcoffee.customer`, display name `SMART Coffee & Bakery`, Android backup disabled, cleartext denied in main/release and limited to `10.0.2.2` in debug. iOS build was not executed on this Windows host; no device smoke test was possible.
- `FILELIST.txt` and `MANIFEST.sha256` were regenerated after this slice and verified against the current project files.
