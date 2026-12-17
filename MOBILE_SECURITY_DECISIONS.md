# Mobile Security Decisions — Phase 1A

## Environment and transport

- `API_BASE_URL`, `APP_ENV`, and the debug-only host allowlist are compile-time
  configuration. No production host or secret is bundled.
- Empty, malformed, credential-bearing, query-bearing, fragment-bearing, or
  unsupported API base URLs are rejected.
- Release and profile builds require HTTPS.
- Debug HTTP is accepted only for an explicitly allowlisted host. The Android
  debug network-security resource permits only the emulator alias `10.0.2.2`;
  the main/release policy denies cleartext. No LAN host is allowlisted.
- iOS retains its default App Transport Security policy; debug HTTP exceptions
  are not configured there, so iOS development must use HTTPS.
- No full URL is logged. Query values are redacted.

## API contract boundary

The typed success/error envelope shape follows the Phase 1A task specification.
The repository API contract inventory still has no verified endpoint/envelope
evidence. Therefore these models are a client-side contract foundation only;
they do not assert that a backend endpoint exists or make a request.

## Session and logging

- Session states and the repository interface are present; no access token,
  refresh token, cookie, or credential persistence is implemented.
- No secure-storage or cookie package is added. Phase 1B requires the verified
  backend session contract and an approved native HttpOnly refresh-session design.
- Safe logging is disabled outside debug builds by default. In debug it redacts
  authorization, proxy authorization, cookies, passwords, token/secret/API-key
  fields, bearer values, and URL query values. Unknown objects are reduced to a
  bounded type description.
- API request/response bodies are not logged.

## Dependencies

`go_router` is used for the app routes. SDK localization plus `intl` generate
typed English/Khmer strings. No networking, state-management, JSON-generation,
secure-storage, analytics, crash-reporting, or shopping/payment packages are
added because their runtime behavior is outside Phase 1A.

## Theme provenance

The active Customer Web CSS provides these source tokens:

| Mobile token | Value | Evidence |
|---|---|---|
| Warm surface | `#FBFBF9` | Active `app/globals.css` background |
| Text / coffee brown | `#1C1A19` | Active `app/globals.css` foreground |
| Caramel accent | `#C48A56` | Active `app/globals.css` primary |
| Text secondary | `#6E5E4F` | Active `app/globals.css` muted foreground |
| Border | `#E5E3DF` | Active `app/globals.css` border |
| Large radius | 20 px | Active `app/globals.css` radius |

The supplied screenshot was not present in the inspected Customer Web tree.
Success green `#2E7552`, the 4 px spacing scale, and 48 px touch target are
provisional mobile tokens, not approved Customer Web design tokens. No web assets
or fonts were copied; platform fonts are used.

## Phase 1A.1 Security Verification — 2026-12-16

- Android main manifest declares INTERNET permission and `android:allowBackup="false"`.
- Main/release network policy denies cleartext. Debug policy allows cleartext only to `10.0.2.2`.
- Android namespace/application ID and iOS bundle ID are `com.smartcoffee.customer`; both display names are `SMART Coffee & Bakery`.
- Release Android signing still uses the debug signing configuration. No production signing credentials are present in the app configuration; this build is not distribution-ready.
- Source and dependency manifests contain no token persistence or cookie-jar implementation. Phase 1A remains session contracts only; access-token persistence and refresh-cookie handling are not implemented.
- No production API URL or secret was found in the inspected app source/configuration.

## Phase 1A.2 Public UI Security Verification — 2026-12-17

- The public UI slice adds no HTTP client calls, backend endpoints, token/cookie storage, or credential persistence. Login and Registration perform local form validation only and show explicit non-connected feedback.
- Verified registration validation constraints align with backend `RegisterRequest`: full name max 150, valid email max 320, password length 10–128, and supported language values only. Confirmation is client-only and no request payload is sent.
- Android main manifest retains `android:allowBackup="false"`; main/release network policy denies cleartext and debug policy permits it only for `10.0.2.2`.
- No production signing credentials, API secrets, or distribution configuration were added. The debug APK is not a production release artifact.
- No authenticated screen or success navigation exists in this slice; subsequent authentication work remains gated on approved session contracts.
