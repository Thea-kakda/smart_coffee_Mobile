# Mobile Blocker Register — Phase 1A

| ID | Status | Blocker | Evidence / impact | Resolution required |
|---|---|---|---|---|
| MOB-001 | OPEN — build gate blocked | No compatible JDK is available for the aligned Gradle wrapper. | Flutter selects Android Studio JDK `25.0.4.1`; Gradle 8.9 fails in its embedded Kotlin DSL version parser with `IllegalArgumentException: 25.0.4.1` at `JavaVersion.parse`. Direct wrapper inspection reports JDK `26.0.1`. Existing AGP is 8.7.0 and Kotlin plugin is 1.8.22. No JDK 17 was found in the inspected Java/Android Studio JDK locations. | Provide a compatible JDK (JDK 17 is the conservative AGP 8.7 baseline) and rerun the APK build. No JDK was installed in this task. |
| MOB-002 | OPEN — tooling warning | Android SDK command-line tools are missing and license status is unknown. | `flutter doctor -v` reports Android SDK 36.0.0, missing `cmdline-tools`, and unknown license status. SDK platform `android-36.1` and build-tools `36.0.0` are present. | Install/authorize the required Android SDK components outside this implementation run, then rerun `flutter doctor -v` and the build. |
| MOB-003 | INFORMATIONAL | No Android emulator or device is connected. | `flutter devices` lists Windows, Chrome, and Edge only. | Device smoke testing requires an Android emulator or device. APK build and widget tests are separate checks. |
| MOB-004 | PLATFORM LIMITATION | iOS build and simulator verification unavailable on Windows. | No macOS/Xcode host is available. iOS identifiers are source-configured only. | Verify iOS configuration/build on an authorized macOS/Xcode host. |
| MOB-005 | PHASE 1B GATE | Backend customer API and session contracts are not verified. | The API contract inventory is a template and contains no verified endpoints. Phase 1A issues no backend requests. | Verify actual backend contracts and approve the session architecture before Phase 1B. |

## Phase 1A.1 Revalidation — 2026-12-16

| Item | Current status | Evidence / follow-up |
|---|---|---|
| Android debug APK build gate | CLOSED for debug build | Gradle 9.7.1 failed with `unable to resolve class groovy.xml.QName`; after aligning the wrapper to Gradle 8.9, `flutter build apk --debug` succeeded. APK SHA-256 is recorded in `MOBILE_IMPLEMENTATION_PROGRESS.md`. |
| JDK 21 | NOT INSTALLED | Flutter's verbose APK build selected Android Studio JDK 25.0.4.1 and succeeded. Direct `gradlew --version` uses PATH Oracle JDK 26.0.1. No JDK 21 is present in the inspected standard JDK locations. Do not install JDK 21 without owner approval. |
| Android command-line tools | MISSING | `cmdline-tools` and `sdkmanager` are absent from the configured Android SDK. Owner approval is required before installing `cmdline-tools;latest`. |
| Android SDK licenses | UNKNOWN | `flutter doctor -v` cannot determine license status. Do not accept licenses without owner approval. |
| Android SDK platform/build tools/NDK | PRESENT | API 35 and 36.1 platforms, build-tools 34.0.0 and 36.0.0, and NDK 26.3.11579264 are installed. |
| Android device/emulator | NOT CONNECTED | `flutter devices` lists Windows, Chrome, and Edge only. |
| iOS build | NOT EXECUTED | This host is Windows; verify on authorized macOS/Xcode. |
| Phase 1B session work | BLOCKED | Verify actual backend session contracts and obtain architecture approval before implementing authentication or credentials. |

## Phase 1A.2 Public UI Revalidation — 2026-12-17

| Item | Current status | Evidence / follow-up |
|---|---|---|
| Android debug APK build gate | PASSED | `flutter build apk --debug` succeeded; APK SHA-256 `72cfd00dea26d4b008c9142e4d76fa34b3372ca9d10dd446e4fe38ba0388c42a` is recorded in `MOBILE_IMPLEMENTATION_PROGRESS.md`. |
| Public UI verification gate | PASSED | `flutter pub get`, `flutter gen-l10n`, formatting check, `flutter analyze`, and all 66 tests passed. Small-viewport, large-text, validation, navigation, and explicit non-connected states are covered. |
| Android device/emulator | NOT CONNECTED | Device smoke testing remains unavailable; widget tests and debug APK build are separate checks. |
| iOS build | NOT EXECUTED | No macOS/Xcode host is available; source identifiers/configuration were inspected only. |
| Android command-line tools / licenses | UNCHANGED | Prior status remains: `cmdline-tools` missing and license status unknown. No SDK/JDK component was installed or license accepted. |
| Phase 1B session work | BLOCKED | Public UI performs no backend authentication or credential persistence. Verify session contracts and obtain architecture approval before Phase 1B. |
