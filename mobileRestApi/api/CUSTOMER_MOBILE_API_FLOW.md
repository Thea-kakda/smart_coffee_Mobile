# Customer Mobile API Flow

This flow describes the existing backend contract and flags gaps. “Ready” for a request means the route exists, not that an external provider or full business workflow is production-ready.

## Flow

```text
App Initialization
    ↓
Login / Session Restore
    ↓
Store Selection
    ↓
CUSTOMER_APP Catalog
    ↓
Product Details
    ↓
Variant / Customization
    ↓
Cart
    ↓
Promotion Quote (optional)
    ↓
Checkout
    ↓
Order Created
    ↓
Payment (only verified method)
    ↓
Backend Settlement
    ↓
Order Detail
    ↓
Receipt
```

| Transition | Required endpoint/state | Error recovery | Cache invalidation | Idempotency |
|---|---|---|---|---|
| App initialization | Load configured API base URL; keep access token in memory only. | Missing/invalid base URL is a client configuration failure, not an API error. Require HTTPS for release/profile. | Start with empty user/cart/order caches. | None. |
| Session restore | `POST /api/v1/auth/refresh` with platform-managed HttpOnly `refresh_token` cookie. On success use new `AuthResponse.accessToken`, then call `GET /api/v1/users/me/access-context`. | **Backend BLOCKED:** refresh does not reject disabled users or locked credentials; reused-token family revocation is attempted in the same transaction that throws; no concurrent-rotation guard is present. JWT filtering rejects non-ACTIVE access tokens but does not stop refresh-cookie rotation. Sign-in recovery must not assume these controls work until backend remediation is verified. Native cookie/device proof remains PENDING. | Clear identity-bound caches on refresh failure or account change. | Client single-flight is required but cannot substitute for a backend rotation guard. Refresh has no command idempotency key. |
| Login / registration | `POST /api/v1/auth/login` or `/register`; both return access token and `Set-Cookie`. Registration creates customer profile and session directly. | Show generic invalid credentials on 401; disabled/locked account details are not distinguished. Current login failure counter/lockout mutation rolls back with the unchecked exception; backend security remediation is BLOCKED. No OTP step exists. Do not auto-retry credential writes. | Replace in-memory identity and clear prior user's data. | Not idempotent. |
| Store selection | Public `GET /api/v1/stores?search=&page=0&size=20` and optionally `GET /api/v1/stores/{storeId}`. | Refresh list/detail on 404 or inactive store. A remembered selection is only a preference. `open` is hard-coded true, not operating-hours evidence. No GPS/distance fields exist. | Store change invalidates catalog and cart selection; each store has its own cart. | Read-only. |
| Catalog | Public `GET /api/v1/app/stores/{storeId}/catalog` with search/category/availability/pagination. `GET /api/v1/categories` is a global active category list. | 404 means store not active/not found; do not switch to CUSTOMER_WEB/POS routes. Use returned availability reasons; refetch detail if stale. | Cache key includes storeId and query. Revalidate after store changes and before cart mutations. Image URLs are short-lived. | Read-only. |
| Product details | `GET /api/v1/app/stores/{storeId}/catalog/products/{productId}`. | Hidden/non-offered product can return 404. If `orderable` is false or options unavailable, do not assume the product can be configured. | Invalidate detail after catalog changes/known expiry; backend will validate on add. | Read-only. |
| Variant/customization | Build configuration from `variants`, `customizationGroups`, `optionAvailability`; use only backend defaults. | Required/min/max/selection type and availability rules are rechecked on cart add/configure. Resolve `INVALID_CUSTOMIZATION_SELECTION`, `ACTIVE_RECIPE_REQUIRED`, `VARIANT_INACTIVE`, or stock conflicts by refreshing detail and asking user to reselect. Configuration PUT has a null-variant contract discrepancy; send explicit variant ID. | New selection invalidates old quote and cart totals. | Cart configuration accepts optional key; same request/key replays. |
| Cart | `GET /api/v1/carts/current?storeId=...`; `POST /api/v1/carts/current/items`; PATCH quantity; PUT configuration; DELETE line/all. Current cart lookup creates an ACTIVE cart if missing. Cart TTL is 24h; inventory reservations are backend-managed. | On 409 `PRODUCT_UNAVAILABLE`, `INSUFFICIENT_STOCK`, `CURRENCY_MISMATCH`, `CART_EXPIRED`, or `CART_NOT_ACTIVE`, refetch cart/catalog and explain state. Do not retry add without an idempotency key. On unknown DELETE result, refetch. | Replace local cart snapshot with every mutation response. Clear on checkout success/store/account switch. | Add/quantity/configure support optional UUID keys (one-day retention); delete has no key. |
| Promotion quote (optional) | `POST /api/v1/carts/current/promotion/quote` with `storeId` and `promotionCode`. | `eligible:false` is a normal 200 result; show `reasonCode`. 404 means no owned cart for that store. Quote may be stale or capacity exhausted by checkout; do not show as final discount. | Any cart/product/store change invalidates the quote; request again. | Read-only, no redemption/usage mutation; no key. |
| Checkout | `POST /api/v1/orders` with owned `cartId`, `fulfillmentType`, optional instructions/code, required `Idempotency-Key`. | On 409 refresh cart/quote and resolve price/stock/promotion errors. On timeout, retry only identical body+key or reconcile via own order history. `specialInstructions` is currently ignored/not persisted. DELIVERY has a persisted enum but delivery fee is always zero and no delivery address/schedule contract exists. | On 201 replace cart state with empty/checked-out and use returned order. Drop promotion quote. | Required UUID; 7-day retention. Same key/body replays the stored response; different body conflicts. |
| Order created | Response begins in `AWAITING_PAYMENT` / `PENDING` on the current checkout path. | Do not interpret HTTP order creation as payment success. Keep orderId for detail/receipt. | Invalidate order list and cart caches. | Replayed checkout can return 201 again; `idempotentReplay` is not reliable as a replay signal. |
| Payment | KHQR route exists: `POST /api/v1/payments/khqr`; then `POST /api/v1/payments/{paymentId}/verify`. Do not expose Cash to customer. | Production KHQR adapter throws unsupported-operation; production flow is blocked. Local/test mock payload and “paid” verification are simulations. If create outcome is unknown, repeat same request/key if still available. No GET payment-status route exists; if paymentId is lost there is no dedicated recovery lookup. | Reconcile server payment/order state after backend verification; never set paid from QR display, app callback, or local flag. | Create requires key (7 days); verify has no key and should follow provider retry rules. |
| Backend settlement | Verify/settle only from backend trusted provider flow. | If verification fails or provider is unavailable, show pending/failed state without claiming success. Current production provider is not configured. | Refresh order detail. | Payment provider/settlement idempotency is backend-owned. |
| Order detail | `GET /api/v1/orders/{orderId}`. List via `GET /api/v1/orders?page=&size=`. | 404 can mean absent or not owned. 401 triggers one session refresh attempt, then sign-in. | Refresh after payment/known state transition; parse Instant in UTC and display in Asia/Phnom_Penh. | Read-only. |
| Receipt | `GET /api/v1/orders/{orderId}/receipt`; list may be empty before a settled payment. | `PENDING`/`PROCESSING`: retry later with bounded client policy; `FAILED`: show safe failure reason; `ISSUED`: open returned signed URL. There is no separate receipt-download API. | Refresh receipt list for latest issuance; signed URL default lifetime is 10 minutes and is not exposed as an expiry field. | Read-only. |

## Recovery boundaries

- **Unknown checkout response:** reuse the original `Idempotency-Key` and exact request. Do not generate a new key while the first outcome is unknown.
- **Unknown KHQR create response:** only use the same key/request while available. No customer payment-status GET or idempotency-key lookup endpoint exists.
- **401:** allow one single-flight refresh for an authenticated request, replay that eligible original request once, then clear session and request login. Do not retry public endpoints through refresh.
- **Cached price/availability:** display catalog/cart response values, but cart and checkout revalidate. Never trust a client-side total or promotion quote as final.
- **Unavailable workflow:** delivery, OTP, password reset, account deletion, push registration, wallet/top-up, and loyalty redemption are not end-to-end Mobile APIs in the inspected contract.
