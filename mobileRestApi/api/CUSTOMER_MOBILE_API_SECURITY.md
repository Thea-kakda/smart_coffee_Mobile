# Customer Mobile API Security

## Security matrix

| Feature | Authentication | Ownership | Store scope | Retry safety |
|---|---|---|---|---|
| Auth | Register/login public; refresh uses HttpOnly cookie; logout may clear optional cookie; logout-all requires valid actor/Bearer in controller logic | Refresh session/user | None | Login/register not automatically retryable; refresh single-flight only; logout can be repeated; logout-all invalidates prior access tokens. Backend M1 remediation is **BLOCKED**; native cookie/device proof is **PENDING**. |
| Profile | Bearer | `/me` routes are structurally self-scoped | Preferred store is validated active; no admin scope | Reads safe; updates repeatable, but customer-profile PUT replaces fields |
| Stores | Public | None | Only active stores returned | Read safe |
| Catalog | Public | None | Active store + server-owned `CUSTOMER_APP` channel; no caller channel selector | Read safe; signed image links expire |
| Cart | Bearer | Resolved customer owns ACTIVE cart and item | One store per cart; add requires active store | Add/quantity/configure use optional UUID key; DELETE has no key |
| Promotion | Bearer | Quote is built from caller's own cart | Requested store must match own current cart | Read-only advisory; no redemption/key |
| Checkout | Bearer | Cart is locked/resolved for caller's customer | Store derived from cart and checked active | Required UUID key, 7-day same-body replay |
| Payment | Bearer | KHQR/verify load caller-owned order | Inherited from order; cash also checks posted store matches | KHQR create required key; verify has no key; no status GET |
| Orders | Bearer | Customer ID is derived from caller; other customer's order returns 404 | Persisted store not exposed in customer DTO | Reads safe |
| Receipts | Bearer | Owner or scoped staff with `order:admin-read`; other customer receives 404 | Staff read checks order store scope | Read safe; retrieve fresh signed URL when needed |
| Notifications | Bearer | Recipient rows filtered by authenticated user | No store scope | Reads safe; read/read-all state-setting |
| Loyalty | Bearer | Customer resolved from authenticated user | No store scope | Read safe |

Named permission codes are not required for the customer routes above unless stated; authentication and ownership checks still apply. Public customer routes are read-only store discovery, category listing, and the dedicated Customer App catalog. Do not expose `/api/v1/management/**` to the Mobile app.

## Native session rules

1. Keep access token in memory. `AuthResponse.accessToken` is the only token in JSON; do not log or persist it.
2. The refresh token is only the HttpOnly `refresh_token` cookie with path `/api/v1/auth`. Never read it into Dart or store it in SharedPreferences.
3. Use a cookie-capable platform HTTP integration that preserves the cookie on Android/iOS. Login/register/refresh set/rotate it; logout/logout-all clear it.
4. Refresh is single-use rotation. Implement one in-flight refresh promise/future shared by concurrent requests and allow one retry of each eligible original request after refresh. Never replay a command with a new idempotency key merely because it timed out.
5. Account switch: call logout when possible, clear in-memory access token and user-specific caches, and isolate/clear the prior account's cookie jar before the next login.
6. Disabled/locked credentials on login get a generic 401, but the failed-login mutation currently rolls back: `AuthenticationService#login` calls `UserCredential.failure()` and throws `UnauthorizedException` inside `@Transactional`. Refresh also does not check user status or credential lock before minting a new session. The JWT filter rejects access tokens for non-ACTIVE users, but this does not prevent refresh-cookie rotation; a locked credential on an ACTIVE account is not checked by the filter. Treat these as backend security blockers.
7. Cookie `Secure` defaults false in `AuthController` property injection; production HTTPS deployment must set `app.security.cookie.secure=true`. SameSite default is `Lax`. Do not weaken TLS validation.

## Verified security findings and integration constraints

- **Bare 401:** `SecurityConfig` uses `HttpStatusEntryPoint(401)`. An invalid/missing bearer may have an empty body; client should map status to unauthenticated without JSON parsing. Business exceptions can instead produce an error envelope.
- **403:** Authenticated permission failures are `AUTH_FORBIDDEN`; store scope denials may be `STORE_ACCESS_DENIED`. Do not retry with a different customer/store identifier to bypass scope.
- **Customer ownership:** cart and checkout resolve customer profile from the authenticated user; order/payment/receipt queries use owner checks. Orders and receipt reads return 404 for another customer's resources, not 403.
- **Cross-store behavior:** carts are customer+store scoped; promotion quote for a different store has no matching cart and returns 404; checkout derives store from cart. Public store/catalog routes do not need customer assignment, but catalog remains server-filtered by store and `CUSTOMER_APP`.
- **Token revocation:** logout-all increments `security_version`; `JwtAuthenticationFilter` rejects older access tokens. Reuse handling calls `revokeFamily` and then throws a runtime `UnauthorizedException` in the same transaction, so durable family revocation is not established under default rollback. `AuthSessionRepository` has no locking lookup, and `AuthSession` has no version field to guard concurrent rotation.
- **Idempotency:** checkout requires a key; payment creation requires a key; cart add/quantity/configuration permit one. Reusing the same key with a different request returns a conflict. For unknown command outcomes, replay only with the same key and same body.
- **No client pricing authority:** cart, quote, checkout, tax, discount, stock and order totals are backend-owned. Never submit totals; never treat a quote or catalog price as final checkout approval.
- **Cash is not a Mobile option:** `POST /api/v1/payments/cash` marks the order paid in `PaymentApplicationService`, but current `PaymentController` and service do not enforce a staff permission. The endpoint only checks order ownership/store match. **BLOCKED** for Mobile; backend authorization must be addressed before exposure.
- **KHQR production not ready:** local/test `MockKhqrPaymentGateway` emits `mock-khqr-payload` and returns paid from mock verification. The `prod` gateway throws `UnsupportedOperationException` until a real adapter is configured. Do not describe mock QR as a production provider or accept a client-side “paid” flag.
- **Receipt object access:** receipt response gives a signed URL rather than MinIO object key/credentials. Default signed download TTL is 10 minutes; no URL expiry field is returned. Use the URL as-is.
- **Push notifications:** no device-token registration API was found; do not send or invent a token-registration route.

## M1 authentication security reconciliation

| Previously reported control | Current checkout evidence | Result |
|---|---|---|
| Failed-login counter and lockout persist | `AuthenticationService#login` mutates `UserCredential.failure()` and throws `UnauthorizedException` in the same `@Transactional` method; the exception is unchecked and no separate mutation service was found. | **BLOCKED — not durable in current source.** |
| Refresh-token reuse durably revokes its family | `AuthenticationService#refresh` calls `AuthSessionRepository#revokeFamily` then throws unchecked `UnauthorizedException` in the same transaction. | **BLOCKED — transaction rollback prevents relying on durable revocation.** |
| Disabled/locked users cannot refresh | `refresh` loads the user but checks neither `UserStatus` nor `UserCredential.locked()` before issuing a new session. | **BLOCKED — replacement cookie/token can be issued.** |
| Rejected refresh issues no replacement token | `AuthController#refresh` sets the cookie only after `service.refresh` returns; an exception exits before `cookie(...)`. | **CONFIRMED for rejected refresh responses.** |
| Concurrent rotation is guarded | `findByRefreshTokenHash` has no lock; `AuthSession` has no version field; no mutation service or durability IT was found. | **BLOCKED — no guard is present in the current checkout.** |

`AuthenticationSecurityMutationService.java` and `AuthSessionDurabilityIT.java` are absent from the current backend checkout. Therefore backend M1 security remediation is **NOT COMPLETE / BLOCKED** based on current source. Native Flutter cookie/session device proof remains **PENDING** and is a separate integration requirement; it cannot compensate for these backend controls.

## Transport and logging

- Use HTTPS for non-local environments. Mobile base URL must be environment-configurable, not committed as a production host.
- Backend CORS is configured with explicit origin allowlist and credentials; native clients are not governed by browser CORS, but must still send cookies correctly for session refresh.
- Never log Authorization/Cookie headers, access or refresh tokens, passwords, payment payloads, or sensitive customer data. Existing Mobile `safe_logger.dart`/security decisions redact sensitive values; keep API bodies out of logs.
- Do not connect Flutter directly to PostgreSQL or MinIO. Use REST and server-issued signed URLs only.
