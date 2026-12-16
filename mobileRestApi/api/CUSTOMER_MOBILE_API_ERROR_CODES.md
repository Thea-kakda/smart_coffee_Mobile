# Customer Mobile API Error Codes and Recovery

Backend contract evidence: `common/api/ApiResponse.java`, `ApiErrorResponse.java`, `GlobalExceptionHandler.java`, `config/SecurityConfig.java`, and the endpoint services listed in `CUSTOMER_MOBILE_API_REFERENCE.md`.

## HTTP status handling

| Status/condition | Backend evidence / body | Flutter behavior |
|---|---|---|
| 200 | Success envelope with endpoint `data`; some notification mutations return `data: null` | Decode the envelope and DTO. Do not assume every successful `data` value is an object; it may be a list or null. |
| 201 | Registration and `POST /api/v1/orders`; success envelope | Treat order creation as an order only, not payment success. For unknown checkout result replay identical body/key. |
| 204 | Logout/logout-all; no response body | Do not parse JSON. Clear local session state as appropriate. |
| 400 | Error envelope, usually `VALIDATION_ERROR`; malformed body is `MALFORMED_REQUEST` | Show field-level messages from `error.details` when present. Do not retry unchanged invalid input. |
| 401 | Can be **empty body** from Spring Security; business auth errors may have envelope `AUTH_UNAUTHORIZED`/`UNAUTHENTICATED` | A refresh-and-replay policy requires one single-flight refresh and one retry maximum, but backend session security is currently **BLOCKED**: disabled/locked status is not rejected by refresh and reuse revocation is not durably established. Do not treat refresh success as proof the account is active. If refresh fails, clear session and show sign-in. A network failure is not 401. |
| 403 | Error envelope from business permission/store authorization, commonly `AUTH_FORBIDDEN` or `STORE_ACCESS_DENIED` | Show access unavailable. Do not silently retry or change identifiers to evade authorization. |
| 404 | Error envelope, common default `RESOURCE_NOT_FOUND` or route-specific code | For order/cart/customer resources, do not reveal another customer's data. Refresh relevant list/state where safe. |
| 409 | Error envelope for state, stock, price, version, payment, promotion, or idempotency conflicts | Re-fetch authoritative state and explain the conflict. Checkout/payment: do not submit with a new key until the previous outcome is reconciled. |
| 429 | No application rate-limit handler, `Retry-After`, or 429 support was found in inspected backend Java API sources | Treat only as a possible gateway/proxy response. Honor `Retry-After` if supplied; bounded backoff; do not invent backend error code. |
| 500 | `GlobalExceptionHandler` emits `INTERNAL_ERROR` envelope for unexpected server exception | Show safe retry/recovery state; include `requestId` in support diagnostics; never claim an order/payment succeeded. For command with idempotency key, reconcile/replay same request/key. |
| 502/503 | No matching application-level mapping was found; may be gateway/load-balancer behavior | Treat as transient infrastructure response only when received. Bounded backoff; commands use same idempotency key/body; do not claim success. |
| Network timeout | No HTTP response; client-side transport condition | Distinguish from HTTP error. Read requests may be retried once by explicit policy. For checkout/payment preserve request body/key and reconcile. |
| Connection failure | No HTTP response; `SocketException`/TLS/connectivity error | Show offline/unreachable state; do not map to 401. Retry reads only after connectivity returns; commands preserve idempotency identity. |
| Malformed JSON request | Backend 400 envelope code `MALFORMED_REQUEST` | Correct request serialization; do not retry unchanged payload. |
| Malformed JSON response | Client parser failure, not a backend error code | Report as protocol/server response failure; retain HTTP status/request ID if available; do not treat as empty success. |

## Verified backend codes

**Session-security caveat:** the current backend source does not confirm M1 remediation for persistent failed-login lockout, disabled/locked-user refresh rejection, durable token-family revocation, or concurrent rotation. See the M1 evidence table in `CUSTOMER_MOBILE_API_SECURITY.md`; these are readiness blockers, not additional HTTP error codes.

These are codes present in the inspected handler/service/controller logic. They are not exhaustive for every internal workflow and should be handled with a fallback.

### Common

| HTTP | Code | Meaning / handling |
|---|---|---|
| 400 | `VALIDATION_ERROR` | Request validation failed; `details[]` entries contain `field`, `code`, `message`. |
| 400 | `MALFORMED_REQUEST` | Missing/unreadable/invalid JSON body. |
| 401 | `AUTH_UNAUTHORIZED` | Business authentication failure (e.g. invalid login/session). |
| 401 | `UNAUTHENTICATED` | Missing required refresh cookie, emitted in an envelope. |
| 403 | `AUTH_FORBIDDEN` | Required permission absent. |
| 403 | `STORE_ACCESS_DENIED` | Authenticated staff actor lacks target-store access where enforced. |
| 404 | `RESOURCE_NOT_FOUND` | Default resource-not-found code; endpoints may use more specific codes. |
| 409 | `VERSION_CONFLICT` | Optimistic locking conflict; refetch before acting. |
| 409 | `CONFLICT` | Generic conflict when no specific code is supplied. |
| 500 | `INTERNAL_ERROR` | Unexpected backend exception; response does not expose stack details. |

### Customer operations

| HTTP | Codes evidenced | Applies to |
|---|---|---|
| 409 | `EMAIL_ALREADY_REGISTERED` | Registration. |
| 404 | `STORE_NOT_FOUND`, `PRODUCT_NOT_FOUND`, `CATEGORY_NOT_FOUND` | Store/catalog. Hidden channel product also resolves to not found. |
| 400 | `ACTIVE_RECIPE_REQUIRED`, `INVALID_CUSTOMIZATION_SELECTION`, `VARIANT_NOT_FOUND`, `VARIANT_PRODUCT_MISMATCH`, `INVALID_VARIANT_PRICE` | Cart configuration validation. Some validation paths use generic `VALIDATION_ERROR`. |
| 409 | `PRODUCT_UNAVAILABLE`, `CURRENCY_MISMATCH`, `VARIANT_INACTIVE`, `INSUFFICIENT_STOCK`, `IDEMPOTENCY_KEY_REUSED`, `IDEMPOTENCY_REQUEST_IN_PROGRESS`, `CART_NOT_ACTIVE`, `CART_EXPIRED`, `CART_ALREADY_CHECKED_OUT`, `EMPTY_CART`, `PRICE_CHANGED` | Cart/checkout; actual code depends on failure point. |
| 404 | `CART_NOT_FOUND`, `CART_ITEM_NOT_FOUND` | Promotion quote with no matching cart; cart line lookup. Other missing customer order/payment paths commonly use default `RESOURCE_NOT_FOUND`. `ORDER_NOT_FOUND` is also used on staff/admin order-read paths, not the customer-owned order query. |
| 200 quote data | `PROMOTION_NOT_FOUND`, `PROMOTION_NOT_ACTIVE`, `PROMOTION_NOT_STARTED`, `PROMOTION_EXPIRED`, `PROMOTION_STORE_NOT_ELIGIBLE`, `PROMOTION_CURRENCY_MISMATCH`, `PROMOTION_CUSTOMER_NOT_ELIGIBLE`, `PROMOTION_NO_ELIGIBLE_ITEMS`, `PROMOTION_MINIMUM_NOT_MET`, `PROMOTION_USAGE_LIMIT_REACHED`, `PROMOTION_CUSTOMER_LIMIT_REACHED`, `PROMOTION_INVALID_CONFIGURATION` | Promotion quote's `reasonCode`, with `eligible:false`; these are quote result reasons, not HTTP errors. Checkout can reject with corresponding 409 code. |
| 409 | `PROMOTION_REQUIRES_REVALIDATION` | Promotion changed between quote/evaluation and checkout reservation. |
| 409 | `ORDER_ALREADY_PAID`, `STORE_MISMATCH`, `INSUFFICIENT_CASH_RECEIVED`, `RATE_STALE`, `PAYMENT_STATE_CONFLICT` | Payment processing. Cash settlement is not a customer Mobile option. |
| 404 | `RESOURCE_NOT_FOUND` | Missing/non-owned customer order, payment, receipt order, or notification recipient. |

If a new code is returned, preserve it for diagnostics and fall back to a safe generic message; do not invent semantics or make control-flow decisions from unrecognized codes.

## Error parsing rules

1. Branch first on HTTP status. For 204 stop; for 401 with empty body synthesize a **client-side** unauthenticated state and do not label it a backend error code.
2. For non-empty API errors parse `success:false`, `error.code`, `error.message`, optional/empty `error.details`, `requestId`, and `timestamp`.
3. Do not use backend `message` as an unsanitized UI string if it may contain user-provided data. Map known codes to localized client copy; retain requestId for support.
4. Distinguish an error envelope from malformed JSON. Malformed JSON response is a protocol failure, not successful empty `data`.
5. Never infer success from a timeout, lost connection, QR payload, or client payment screen.
