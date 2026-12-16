# Customer Mobile API Readiness Matrix

Readiness reflects current source, not a UI or enum alone. “READY WITH CONDITIONS” means the endpoint exists but the stated restriction must be handled.

| Mobile feature | Status | Verified contract / conditions |
|---|---|---|
| Registration | READY WITH CONDITIONS | `/auth/register` creates the customer profile/session and returns access token plus HttpOnly refresh cookie. No OTP gate. Native cookie support required. |
| Login / failed-login lockout | BLOCKED | Login returns generic errors, but `AuthenticationService.login` mutates `UserCredential.failure()` then throws an unchecked exception inside `@Transactional`; current source does not establish durable counter/lockout. |
| Native session restoration (backend) | BLOCKED | Refresh does not reject disabled users or locked credentials. Reuse revocation is attempted in a transaction that then throws; no durable mutation boundary or concurrent-rotation lock/version guard is present. See M1 reconciliation in `CUSTOMER_MOBILE_API_SECURITY.md`. |
| Native Flutter cookie/session device proof | PENDING | Platform cookie handling, rotation, account switching, secure storage boundaries, and single-flight behavior still require native device integration proof. This is separate from the blocked backend security remediation. |
| Store selection | READY WITH CONDITIONS | Public list/detail of active stores. `open` is hard-coded true, not actual operating-hours data. No GPS/distance output. |
| Catalog | READY WITH CONDITIONS | `/api/v1/app/stores/{storeId}/catalog` is a server-owned CUSTOMER_APP surface; do not substitute Customer Web/POS. Availability and image links may change/expire. |
| Product configuration | READY WITH CONDITIONS | Product detail exposes variants/effective groups/defaults/availability. Cart validates again. Cart configuration PUT has null variant semantics mismatch; send explicit variant. |
| Cart | READY WITH CONDITIONS | Customer/store ACTIVE cart, 24-hour TTL, server-managed inventory reservations and snapshots. Optional idempotency on add/quantity/configuration; no calculated totals accepted. |
| Promotion quote | READY WITH CONDITIONS | Own-cart advisory quote with stable reasons; no redemption/usage change. Checkout revalidates; do not promise any live code. |
| Checkout | READY WITH CONDITIONS | `POST /api/v1/orders` is idempotent by required key, revalidates prices/stock, reserves inventory/promotion and computes tax after discount. `specialInstructions` is accepted but not persisted. Pickup/dine-in contract exists. |
| DELIVERY checkout | BLOCKED | `DELIVERY` enum value is accepted/persisted, but order creation sets delivery fee to zero and request has no address/schedule fields; enum is not a production-ready delivery workflow. |
| KHQR payment | BLOCKED | Local/test provider is mock; production gateway throws unsupported-operation until real provider adapter is configured. Do not display as production-ready. |
| Payment status recovery | NOT FOUND | No `GET /api/v1/payments/{paymentId}` or customer payment-status endpoint. Verify is POST and requires known paymentId. |
| Cash payment | BLOCKED | `/payments/cash` settles owner order and has no staff permission guard in current controller/service. Not a Customer Mobile option; requires backend authorization remediation. |
| Order history | READY | Own-customer paginated newest-first `GET /api/v1/orders`; page size max 50. |
| Order detail | READY | Own order only; foreign/missing order returns 404. DTO omits storeId/fulfillment/variant snapshot. |
| Receipt | READY WITH CONDITIONS | Own-order receipt list; empty before settled payment; text/plain artifact; signed URL only when ISSUED and is short-lived. |
| Notifications inbox | READY | Authenticated user recipient list, unread count and read/read-all routes. No device push registration. |
| Push notifications | NOT FOUND / DEFERRED | No customer device-token registration API found. Existing delivery/mock infrastructure is not an API contract. |
| Profile | READY WITH CONDITIONS | Self identity/customer profile reads/updates. `/users/me` PUT is partial-on-null; `/customers/me` PUT is full replacement and omitted boolean is false. |
| Loyalty | READY WITH CONDITIONS | Read-only account fields available; account may be absent. No tiers or redemption. |
| OTP | NOT FOUND | No OTP endpoint in AuthController. |
| Forgot password | NOT FOUND | No password recovery/reset endpoint in AuthController. |
| Account deletion | NOT FOUND | No customer account deletion route found in inspected controllers. |
| Wallet / top-up | NOT FOUND | No wallet or top-up API found in inspected controller surface. |
| Loyalty redemption / points-to-reward | NOT FOUND | Only GET loyalty account endpoint found. |

## Release blockers and backend follow-up evidence

1. **Production KHQR:** implement/configure a real provider adapter and verify server-side verification, expiry, failure, and duplicate/outcome recovery before enabling payment.
2. **Cash permissions:** add/verify staff-only permission enforcement before exposing cash settlement to any customer client.
3. **Payment recovery:** a customer-facing status/read/recovery API is absent; the Mobile app cannot look up an unknown payment if it loses the returned paymentId.
4. **Checkout fields:** persist/handle `specialInstructions` or remove/clarify it in the API; do not imply it reaches store staff.
5. **Delivery:** require delivery business fields and fee/fulfillment behavior before calling the enum a supported customer delivery workflow.
6. **M1 authentication security:** make failed-login/lockout mutations durable, reject disabled/locked users during refresh, durably revoke reused token families, and guard concurrent rotation. Current source does not confirm the prior M1 completion report.
7. **Store open status:** replace or clarify the hard-coded `open:true` before using it as operating-hours information.

Source paths/tests are indexed in `CUSTOMER_MOBILE_API_REFERENCE.md`. This matrix does not authorize implementation of Mobile Phase 1B.
