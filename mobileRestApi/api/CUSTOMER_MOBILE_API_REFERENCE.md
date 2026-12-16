# SMART Coffee & Bakery — Customer Mobile API Reference

**Scope:** Existing Spring Boot backend contract for the Flutter customer app.  
**Evidence date:** 2026-12-14.  
**Backend root:** `E:\cafe\BACKEND\smart-coffee-backend`.  
**Important:** This is a source-based contract, not a promise that every feature is production-ready. No backend/mobile source code was changed to produce it.

## 1. Contract conventions

The base URL is environment-configured; append the exact paths below. The Mobile project currently reads `API_BASE_URL` as a compile-time value in `lib/app/config/app_environment.dart`. Release/profile builds require HTTPS. The examples use reserved documentation values, not real hosts, credentials, accounts, products, prices, or promotions.

### Success and error envelopes

Controller success responses use:

```json
{
  "success": true,
  "data": {},
  "requestId": "00000000-0000-4000-8000-000000000001",
  "timestamp": "2026-12-14T10:00:00Z"
}
```

`data` is the endpoint payload. The `requestId` and `timestamp` come from `ApiResponse<T>`. `204 No Content` endpoints have no envelope.

Business/validation errors are:

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Request validation failed",
    "details": [
      {
        "field": "email",
        "code": "INVALID_VALUE",
        "message": "must be a well-formed email address"
      }
    ]
  },
  "requestId": "00000000-0000-4000-8000-000000000001",
  "timestamp": "2026-12-14T10:00:00Z"
}
```

`GlobalExceptionHandler` wraps `BusinessException`, validation, malformed-body, and server errors. Spring Security's `HttpStatusEntryPoint` can return a **bodyless 401** before a controller/exception handler runs. A missing refresh cookie instead maps to an enveloped 401. Always branch on HTTP status before attempting to decode the error envelope.

### Headers, money, pagination, and identifiers

- Send `Accept: application/json`; send `Content-Type: application/json` when a body exists.
- Protected routes use `Authorization: Bearer <access-token>`. The access token is returned in `AuthResponse`; keep it in memory.
- Send a UUID `Idempotency-Key` on checkout and payment creation. Cart add/quantity/configuration support an optional UUID key. Do not invent a key for reads or unsupported operations.
- UUIDs are serialized as strings. Money is serialized as JSON numbers by the response DTOs; retain decimal precision in Dart (for example `Decimal` or a decimal string conversion), not `double`, for calculations. Never calculate or submit authoritative totals.
- `PaginatedResponse<T>` is `{ "items": [...], "pagination": { "page", "size", "totalElements", "totalPages", "first", "last" } }`. Pages are zero-based. Clamp requested size to the endpoint's verified maximum.
- Backend timestamps use Java `Instant`; parse as UTC. Convert to `Asia/Phnom_Penh` only for display.

### Readiness vocabulary

- **READY:** safe customer contract for the described scope.
- **READY WITH CONDITIONS:** contract exists; heed the listed product/provider/contract limits.
- **BLOCKED:** do not integrate as a customer feature until the identified issue is resolved.
- **NOT FOUND:** no corresponding endpoint was found in the inspected controller surface.

## 2. Authentication and session endpoints

`AuthResponse` fields are exactly `userId`, `fullName`, `email`, `preferredLanguage`, `accessToken`. Refresh token is **not** in JSON; the controller sets an HttpOnly cookie named `refresh_token`, path `/api/v1/auth`. Cookie `Secure` is configurable and defaults to `false` in the annotation; configure it `true` behind production HTTPS. `SameSite` is configurable and defaults to `Lax`. The cookie max-age is calculated from the refresh-session expiry.

### POST `/api/v1/auth/register`

- **A-C:** Registration; `POST /api/v1/auth/register`; `AuthController#register`.
- **D-E:** PUBLIC; no permission. The operation creates a customer user/profile and logs the new user in.
- **F-G:** New account owns the returned `userId` and its customer profile; no store scope.
- **H-I:** JSON body; no path/query parameters.
- **J — `RegisterRequest`:**

  ```json
  {
    "fullName": "Mobile Example",
    "email": "mobile-example@example.invalid",
    "password": "replace-with-a-valid-password",
    "preferredLanguage": "km-KH"
  }
  ```

  `fullName` is required (max 150), `email` required/valid (max 320), password required (10–128 chars), language required and one of `en`, `km`, `en-US`, `km-KH`. Locale aliases are normalized by the service.
- **K-L:** `ApiResponse<AuthResponse>`; **201 Created** and `Set-Cookie`.
- **M:** 400 `VALIDATION_ERROR`; 409 `EMAIL_ALREADY_REGISTERED`; malformed body 400 `MALFORMED_REQUEST`.
- **N-O:** Not an idempotent operation; do not retry automatically after an unknown network outcome or submit the password repeatedly.
- **P:** Parse the success envelope, keep `accessToken` only in memory, and let the native cookie-capable HTTP layer receive/store `Set-Cookie` without reading the HttpOnly token.
- **Q:** `modules/auth/api/AuthController.java#register`, `RegisterRequest.java`, `AuthResponse.java`, `AuthenticationService.java#register`; `src/test/java/com/smartcoffee/modules/auth/CustomerRegistrationAndSecurityIT.java`; **READY WITH CONDITIONS** (native cookie support required; OTP is not part of registration).

### POST `/api/v1/auth/login`

- **A-C:** Login; `POST /api/v1/auth/login`; `AuthController#login`.
- **D-E:** PUBLIC; no permission.
- **F-G:** Authenticates the account; no store scope.
- **H-I:** JSON body; no path/query parameters.
- **J — `LoginRequest`:** `{"email":"mobile-example@example.invalid","password":"replace-with-the-account-password"}`. Both fields are required; email is validated.
- **K-L:** `ApiResponse<AuthResponse>`; **200 OK** and rotated/new `Set-Cookie`.
- **M:** 400 `VALIDATION_ERROR`; 401 `AUTH_UNAUTHORIZED` for invalid credentials. Disabled users and locked credentials follow the same generic invalid-credentials response; the response does not disclose which condition occurred.
- **N-O:** Not idempotent; avoid automatic retries. **Current security limitation:** `AuthenticationService#login` calls `UserCredential.failure()` and then throws `UnauthorizedException` inside the same `@Transactional` method. Because `UnauthorizedException` extends `RuntimeException`, Spring's default rollback means failed-login increments/lockout are not durable. No separate `AuthenticationSecurityMutationService` was found in the current backend checkout.
- **P:** Replace the in-memory access token only after a valid success response. Do not persist the password or token.
- **Q:** `AuthController.java#login`, `AuthenticationService.java#login`, `UserCredential.java#failure`; current login counter mutation rolls back with the thrown runtime exception. **BLOCKED** until failed-login counting/lockout is durably implemented and tested.

### POST `/api/v1/auth/refresh`

- **A-C:** Restore/rotate session; `POST /api/v1/auth/refresh`; `AuthController#refresh`.
- **D-E:** COOKIE (`refresh_token`); no Bearer token is required by the service.
- **F-G:** Resolves the session's user; no store scope.
- **H-I:** Send the platform-managed cookie; no JSON body/path/query.
- **J:** No request DTO/body.
- **K-L:** `ApiResponse<AuthResponse>`; **200 OK** and a newly rotated `Set-Cookie`.
- **M:** 401 may be bodyless at Spring Security boundaries; absent cookie is enveloped `UNAUTHENTICATED`; invalid, revoked, expired, or reused refresh session produces `AUTH_UNAUTHORIZED`.
- **N-O:** The service attempts to revoke the family for a stale/reused token, but calls `AuthSessionRepository#revokeFamily` and then throws `UnauthorizedException` inside the same `@Transactional` method; default rollback means durable family revocation is not established. `AuthSessionRepository#findByRefreshTokenHash` has no lock, and `AuthSession` has no version field, so no concurrent-rotation guard is present in these sources. The client must still use **single-flight refresh** and at most one replay of each eligible original request, but that does not replace the missing backend guard.
- **P:** On native Flutter, use an approved cookie-capable client/platform cookie manager for HttpOnly cookies. Never copy the refresh token into Dart storage or manually persist it in SharedPreferences. Clear in-memory access state if refresh fails.
- **Q:** `AuthController.java#refresh`, `AuthenticationService.java#refresh`, `AuthSessionRepository.java#findByRefreshTokenHash`/`revokeFamily`, `AuthSession.java`, `JwtAuthenticationFilter.java`. Refresh does not check `UserStatus` or `UserCredential.locked()` before creating a replacement session. The JWT filter rejects a disabled user's access token after refresh, but the refresh endpoint itself still returns a replacement token/cookie; a locked credential on an ACTIVE user is not checked by the filter. **BLOCKED** for secure session restoration pending backend remediation. `AuthenticationSecurityMutationService.java` and `AuthSessionDurabilityIT.java` were not found in the current backend checkout.

### POST `/api/v1/auth/logout`

- **A-C:** End this session; `POST /api/v1/auth/logout`; `AuthController#logout`.
- **D-E:** COOKIE optional; route is public to Spring Security. No named permission.
- **F-G:** Revokes the supplied refresh session if present; no store scope.
- **H-I:** Send the cookie if available; no body/path/query.
- **J:** No request DTO/body.
- **K-L:** Empty response; **204 No Content** and cookie-clearing `Set-Cookie`.
- **M:** No route-specific business error is documented; malformed transport/network outcomes remain possible.
- **N-O:** No idempotency key; logout with no cookie is a no-op and still clears the cookie. On an uncertain result, clear local access state and let the next session restore determine whether a server session remains.
- **P:** Do not try to parse JSON for 204. Account switching should log out, clear in-memory identity/state, and ensure the cookie jar is scoped/cleared for the previous account before signing in as another user.
- **Q:** `AuthController.java#logout`, `AuthenticationService.java#logout`; **READY**.

### POST `/api/v1/auth/logout-all`

- **A-C:** Revoke all sessions; `POST /api/v1/auth/logout-all`; `AuthController#logoutAll`.
- **D-E:** BEARER required by `CurrentActorProvider`; no named permission.
- **F-G:** Self-scoped by authenticated `userId`; no store scope.
- **H-I:** `Authorization: Bearer ...`; no body/path/query.
- **J:** No request DTO/body.
- **K-L:** Empty response; **204 No Content**, clearing the refresh cookie.
- **M:** 401 when no valid actor; old access tokens fail subsequent authorization after `security_version` increments.
- **N-O:** No idempotency header; calling again with a fresh valid token is safe, but an expired old token cannot authorize the call.
- **P:** Clear access token and user-bound caches after success. Do not decode a 204 body.
- **Q:** `AuthController.java#logoutAll`, `AuthenticationService.java#logoutAll`, `JwtAuthenticationFilter.java`; `CustomerRegistrationAndSecurityIT#logoutAllInvalidatesPreviouslyIssuedAccessToken`; **READY**.

**Not found:** OTP verification/resend and forgot-password/reset endpoints are not mapped by `AuthController`. The Customer Web's corresponding unavailable states are not evidence of a backend API.

## 3. Customer identity and profile

`userId` identifies the authenticated identity; `customerId` identifies its customer profile and is the cart/order/loyalty ownership anchor. Do not substitute one for the other.

### GET `/api/v1/users/me`

- **A-C:** User identity profile; `GET /api/v1/users/me`; `UserController#me`.
- **D-E:** BEARER; authentication only, no named permission.
- **F-G:** Self-scoped via token subject; no store scope.
- **H-I:** Bearer header; no path/query/body.
- **J:** None.
- **K-L:** `ApiResponse<UserResponse>` fields `userId`, `fullName`, `email`, `preferredLanguage`, `status`; **200**.
- **M:** 401 (security-layer response can be empty); 404 `RESOURCE_NOT_FOUND` if identity row is absent.
- **N-O:** Read-only and safe to retry.
- **P:** Use `userId` for identity and do not infer roles from the profile response.
- **Q:** `identity/api/UserController.java#me`, `identity/api/UserResponse.java`, `identity/application/UserQueryService.java#me`; **READY**.

### PUT `/api/v1/users/me`

- **A-C:** Update identity profile; `PUT /api/v1/users/me`; `UserController#updateMe`.
- **D-E:** BEARER; authentication only.
- **F-G:** Self-scoped; no store scope.
- **H-I:** Bearer + JSON body; no path/query.
- **J — `UpdateUserProfileRequest`:** Fields `fullName` (max 150), `phone` (if supplied must match `+855` plus 8 or 9 digits), `preferredLanguage` (`en`, `km`, `en-US`, `km-KH`). Example: `{"fullName":"Mobile Example","phone":"+85512345678","preferredLanguage":"km-KH"}`. Each field is optional; null/omitted means **leave unchanged**, despite HTTP PUT.
- **K-L:** `ApiResponse<UserResponse>`; **200**.
- **M:** 400 `VALIDATION_ERROR` with field details; 401; 404 `RESOURCE_NOT_FOUND`.
- **N-O:** No idempotency key; repeating the same profile values is safe.
- **P:** This is partial-update behavior over PUT. Do not send nulls to clear user fields; phone has no clear operation in this DTO.
- **Q:** `UserController.java#updateMe`, `UpdateUserProfileRequest.java`, `UserQueryService.java#update`; `CustomerRegistrationAndSecurityIT#putUsersMeValidatesPhoneAndPersistsValidValue`; **READY**.

### GET `/api/v1/customers/me`

- **A-C:** Customer profile; `GET /api/v1/customers/me`; `CustomerProfileController#get`.
- **D-E:** BEARER; authentication only.
- **F-G:** Self-scoped by authenticated user resolved to customer profile; no store scope.
- **H-I:** Bearer; no body/path/query.
- **J:** None.
- **K-L:** `ApiResponse<CustomerProfileResponse>` fields `customerId`, `userId`, `preferredStoreId`, `loyaltyNumber`, `birthDate`, `marketingOptIn`; **200**.
- **M:** 401; 404 `RESOURCE_NOT_FOUND` when no profile exists.
- **N-O:** Read-only, safe to retry.
- **P:** Keep customerId distinct from userId. `birthDate` is a date-only value (`YYYY-MM-DD`).
- **Q:** `customer/api/CustomerProfileController.java#get`, `CustomerProfileResponse.java`, `CustomerProfileService.java#getByUser`; **READY**.

### PUT `/api/v1/customers/me`

- **A-C:** Replace customer profile fields; `PUT /api/v1/customers/me`; `CustomerProfileController#update`.
- **D-E:** BEARER; authentication only.
- **F-G:** Self-scoped. `preferredStoreId`, if non-null, must identify an active store; no access restriction beyond active-store validation.
- **H-I:** Bearer + JSON body; no path/query.
- **J — `UpdateCustomerProfileRequest`:** `{"preferredStoreId":"00000000-0000-4000-8000-000000000010","birthDate":"1990-01-02","marketingOptIn":false}`. Fields are `preferredStoreId`, `birthDate`, `marketingOptIn`; the primitive boolean defaults to false if omitted.
- **K-L:** `ApiResponse<CustomerProfileResponse>`; **200**.
- **M:** 400 `MALFORMED_REQUEST` or `VALIDATION_ERROR`; 401; 404 `RESOURCE_NOT_FOUND` for missing profile or inactive preferred store.
- **N-O:** No idempotency key; same full replacement payload is safe to repeat.
- **P:** Unlike `/users/me`, this PUT replaces all three fields: null clears nullable values and omitted `marketingOptIn` becomes false. Send the complete current state to avoid accidental clearing/opt-out.
- **Q:** `customer/api/CustomerProfileController.java#update`, `UpdateCustomerProfileRequest.java`, `CustomerProfileService.java#update`, `customer/domain/CustomerProfile.java#update`; **READY WITH CONDITIONS** (full-replacement semantics).

### GET `/api/v1/users/me/access-context`

- **A-C:** Effective access context; `GET /api/v1/users/me/access-context`; `UserController#accessContext`.
- **D-E:** BEARER; authentication only, no permission code required.
- **F-G:** Self-scoped. `accessibleBranches` is the backend-resolved store scope.
- **H-I:** Bearer; no body/path/query.
- **J:** None.
- **K-L:** `ApiResponse<AccessContextResponse>`: `userId`, `fullName`, `email`, `preferredLanguage`, `status`, `roles`, `permissions`, `globalAccess`, `accessibleBranches[]` (`storeId`, `storeCode`, `storeName`, `timezone`, `defaultCurrency`, `defaultLanguage`, `active`); **200**.
- **M:** 401 (may be bodyless).
- **N-O:** Read-only, safe to retry.
- **P:** Customer apps should not expose staff operations from this response. Revalidate remembered store IDs against the current context when used for authenticated store-scoped work.
- **Q:** `identity/api/UserController.java#accessContext`, `AccessContextResponse.java`, `identity/application/AccessContextQueryService.java`; **READY**.

## 4. Stores and categories

### GET `/api/v1/stores`

- **A-C:** Store discovery; `GET /api/v1/stores`; `StoreController#list`.
- **D-E:** PUBLIC; no permission.
- **F-G:** No user ownership. Lists active stores only; this is a public directory.
- **H-I:** Optional query `search` (default empty), `page` (default 0), `size` (default 20, capped at 100).
- **J:** No body.
- **K-L:** `ApiResponse<PaginatedResponse<StoreResponse>>`; each item has `storeId`, `storeCode`, `storeName`, `address`, `phone`, `timezone`, `defaultCurrency`, `defaultLanguage`, `open`, `active`; **200**.
- **M:** 400 for malformed query values; no route-specific 404.
- **N-O:** Read-only, safe to retry.
- **P:** `open` is currently hard-coded `true` by `StoreQueryService`; it is **not** a verified operating-hours calculation. No GPS coordinates, distance, or hours are returned. Use `active` for store availability and show operating hours only if obtained from a separately verified source.
- **Q:** `organization/api/StoreController.java#list`, `organization/api/StoreResponse.java`, `organization/application/StoreQueryService.java#list`; **READY WITH CONDITIONS**.

### GET `/api/v1/stores/{storeId}`

- **A-C:** Store detail; `GET /api/v1/stores/{storeId}`; `StoreController#get`.
- **D-E:** PUBLIC; no permission.
- **F-G:** No user ownership; only an active store is returned.
- **H-I:** Path `storeId` UUID; no query/body.
- **J:** None.
- **K-L:** `ApiResponse<StoreResponse>` with the fields above; **200**.
- **M:** 400 invalid UUID; 404 `RESOURCE_NOT_FOUND` for absent/inactive store.
- **N-O:** Read-only, safe to retry.
- **P:** Do not interpret `open:true` as actual business hours.
- **Q:** `organization/api/StoreController.java#get`, `StoreQueryService.java#get`; **READY WITH CONDITIONS**.

### GET `/api/v1/categories`

- **A-C:** Active catalog categories; `GET /api/v1/categories`; `CategoryController#list`.
- **D-E:** PUBLIC; no permission. Other category write routes are management functions and excluded from Mobile.
- **F-G:** No user ownership/store parameter; active categories only.
- **H-I:** No path/query/body.
- **J:** None.
- **K-L:** `ApiResponse<List<CategoryResponse>>`; fields `categoryId`, `parentCategoryId`, `code`, `name`, `description`, `imageUrl`, `displayOrder`; **200**.
- **M:** No route-specific business errors.
- **N-O:** Read-only, safe to retry.
- **P:** This endpoint is not paginated or store/channel filtered. Catalog list `categoryId` is the store-specific filter.
- **Q:** `catalog/api/CategoryController.java#list`, `CategoryResponse.java`, `catalog/application/CategoryQueryService.java#list`; **READY**.

## 5. CUSTOMER_APP catalog

Use only `/api/v1/app/stores/{storeId}/catalog`. The backend hard-wires the route to `CUSTOMER_APP`; do not use Customer Web `/api/v1/stores/{storeId}/catalog` or POS routes for Mobile.

### GET `/api/v1/app/stores/{storeId}/catalog`

- **A-C:** Customer App product listing; exact route above; `CustomerAppCatalogController#list`.
- **D-E:** PUBLIC; no permission.
- **F-G:** No user ownership; `storeId` must resolve to an active store. Results are store-scoped and channel-filtered by backend.
- **H-I:** Path `storeId`; optional `search` (default empty), `categoryId`, `availableOnly` (default false), `page` (0), `size` (20, max 100).
- **J:** No body.
- **K-L:** `ApiResponse<PaginatedResponse<ProductSummaryResponse>>`; **200**. Summary fields: `productId`, `productCode`, `categoryId`, `categoryName`, `name`, `description`, `imageUrl`, `price`, `currencyCode`, `available`, `preparationMinutes`, `customizable`, `visible`, `orderable`, `inStock`, `manualState`, `reasonCodes`.
- **M:** 400 invalid UUID/query; 404 `STORE_NOT_FOUND`.
- **N-O:** Read-only, safe to retry; cache only with a freshness policy.
- **P:** `visible`, `orderable`, `inStock`, and legacy `available` are different facts. A visible but unavailable item may remain listed with reason codes. `imageUrl` can be a short-lived signed URL; it can also be null or an existing absolute HTTP(S) URL. Never construct MinIO URLs.
- **Q:** `catalog/api/CustomerAppCatalogController.java#list`, `ProductSummaryResponse.java`, `catalog/application/ChannelCatalogService.java#list`, `ChannelContextResolver.java#resolveApp`; `src/test/java/com/smartcoffee/modules/catalog/ChannelCatalogHttpIT.java`; **READY WITH CONDITIONS**.

### GET `/api/v1/app/stores/{storeId}/catalog/products/{productId}`

- **A-C:** Customer App product detail; `CustomerAppCatalogController#details`.
- **D-E:** PUBLIC; no permission.
- **F-G:** No user ownership; active `storeId`, store offering, and `CUSTOMER_APP` visibility apply.
- **H-I:** Path `storeId`, `productId`; no query/body.
- **J:** None.
- **K-L:** `ApiResponse<ProductDetailsResponse>`; **200**. Fields: `productId`, `productCode`, `categoryId`, `categoryName`, `name`, `description`, `imageUrl`, `price`, `currencyCode`, `available`, `preparationMinutes`, `customizationGroups`, `visible`, `orderable`, `inStock`, `manualState`, `reasonCodes`, `variants`, `optionAvailability`. Unlike the list DTO, detail has no `customizable` boolean.
- **M:** 400 invalid UUID; 404 `STORE_NOT_FOUND`, `PRODUCT_NOT_FOUND`, or hidden/not offered product.
- **N-O:** Read-only, safe to retry.
- **P:** Use detail, not list, to build configuration. Product-level `price` is not a selected-variant quote; a chosen variant's own `price` is authoritative, and option `priceDelta` is additive. Submit selections to cart and use the returned cart price.
- **Q:** `CustomerAppCatalogController.java#details`, `ProductDetailsResponse.java`, `ChannelCatalogService.java#detail`; `ChannelCatalogHttpIT#appRouteResolvesCustomerAppAndAgreesBetweenListAndDetail`; **READY WITH CONDITIONS**.

### Catalog configuration and availability DTOs

- `CatalogVariantResponse`: `variantId`, `code`, `name`, `price`, `currencyCode`, `active`, `orderable`, `inStock`, `reasonCodes`.
- `CustomizationGroupResponse`: `groupId`, `code`, `name`, `selectionType`, `required`, `minimumSelections`, `maximumSelections`, `options[]`, `defaultOptionId`. Each `CustomizationOptionResponse` has `optionId`, `code`, `name`, `additionalPrice`, `available`, `isDefault`.
- `CatalogOptionGroupResponse`: `groupId`, `code`, `name`, `required`, `selectionType`, `minimumSelections`, `maximumSelections`, `atLeastOneValidSelection`, `values[]`.
- `CatalogOptionValueResponse`: `optionId`, `code`, `name`, `priceDelta`, `selectable`, `available`, `reasonCodes`.
- Product and variant availability reason codes are backend-owned. Current source enums include `PRODUCT_NOT_FOUND`, `PRODUCT_INACTIVE`, `PRODUCT_NOT_LISTED`, `PRODUCT_MANUALLY_SOLD_OUT`, `PRODUCT_OUTSIDE_SCHEDULE`, `PRODUCT_CONFIGURATION_UNAVAILABLE`, `PRODUCT_OUT_OF_STOCK`, `ACTIVE_RECIPE_REQUIRED`, `INVENTORY_DATA_INCONSISTENT`, `VARIANT_INACTIVE`, `VARIANT_NOT_OFFERED`, `VARIANT_RECIPE_UNAVAILABLE`, `VARIANT_OUT_OF_STOCK`, `REQUIRED_PACKAGING_UNAVAILABLE`, `OPTION_INACTIVE`, `OPTION_NOT_ALLOWED`, `OPTION_OUT_OF_STOCK`, `OPTION_SOURCE_INGREDIENT_UNAVAILABLE`, `OPTION_TARGET_INGREDIENT_UNAVAILABLE`, `OPTION_EFFECT_CONFLICT`, `REQUIRED_OPTION_GROUP_UNAVAILABLE`, `REQUIRED_OPTION_SELECTION`, `AVAILABILITY_CALCULATION_FAILED`, `RECONCILIATION_CRITICAL`, `UNIT_CONVERSION_ERROR`, `AVAILABILITY_COMPLEXITY_LIMIT`, `CHANNEL_NOT_PUBLISHED`, `CHANNEL_HIDDEN`, `CHANNEL_NOT_ORDERABLE`, `CHANNEL_OUTSIDE_SCHEDULE`, `CHANNEL_OUTSIDE_PUBLICATION_WINDOW`.
- Use only defaults the API declares (`defaultOptionId`/`isDefault`); do not infer a default. Product visibility is filtered before listing pagination; hidden detail is 404. Availability and effective customization rules are resolved server-side and cart revalidates them.

## 6. Cart

All cart routes require Bearer authentication. The active cart is scoped to the resolved customer and one store. `GET current` creates a cart if none exists. Cart TTL is 24 hours; add/quantity/configuration extend it, while a scheduled expiry worker releases reservations. Cart mutations reserve/release inventory transactionally. CartResponse totals are backend outputs; do not submit subtotal/tax/total.

`CartResponse`: `cartId`, `storeId`, `status`, `fulfillmentType`, `currencyCode`, `items`, `subtotal`, `discountAmount`, `taxAmount`, `totalAmount`, `expiresAt`, `version`.  
`CartItemResponse`: `cartItemId`, `productId`, `productCode`, `productName`, `quantity`, `unitBasePrice`, `unitCustomizationPrice`, `lineTotal`, `note`, `customizations`, `variantId`, `variantCode`, `variantName`, `variantUnitPrice`.  
`CartCustomizationResponse`: `groupId`, `optionId`, `groupName`, `optionName`, `quantity`, `additionalPrice`.

### GET `/api/v1/carts/current?storeId={storeId}`

- **A-C:** Current store cart; `CartController#current`.
- **D-E:** BEARER; authentication only.
- **F-G:** Resolved customer's ACTIVE cart for the requested active store.
- **H-I:** Bearer; required query `storeId` UUID; no body.
- **J:** None.
- **K-L:** `ApiResponse<CartResponse>`; **200**.
- **M:** 400 invalid/missing storeId; 401; 404 `RESOURCE_NOT_FOUND` for absent store/customer profile.
- **N-O:** Read has a create-if-absent side effect; retry is safe for the same user/store and returns the same active cart.
- **P:** Cache by `(customer, storeId)` and invalidate after mutations/checkout. A different store means a different cart.
- **Q:** `cart/api/CartController.java#current`, `CartService.java#current`; **READY WITH CONDITIONS**.

### POST `/api/v1/carts/current/items`

- **A-C:** Add cart line; `CartController#add`.
- **D-E:** BEARER; authentication only.
- **F-G:** Owned current cart; `storeId` in body selects active store and product offer.
- **H-I:** Bearer, JSON; optional UUID `Idempotency-Key`; no path/query.
- **J — `AddCartItemRequest`:** `{"storeId":"00000000-0000-4000-8000-000000000010","productId":"00000000-0000-4000-8000-000000000020","variantId":"00000000-0000-4000-8000-000000000030","quantity":1,"note":"No ice","customizations":[{"groupId":"00000000-0000-4000-8000-000000000040","optionId":"00000000-0000-4000-8000-000000000050","quantity":1}]}`. `storeId`/`productId` required; `variantId` optional; quantity 1–99; note max 500; customizations may be empty/null if allowed by resolved rules.
- **K-L:** `ApiResponse<CartResponse>`; **200**.
- **M:** 400 `VALIDATION_ERROR`, `ACTIVE_RECIPE_REQUIRED`, `INVALID_CUSTOMIZATION_SELECTION`, `VARIANT_NOT_FOUND`, `VARIANT_PRODUCT_MISMATCH`, or `INVALID_VARIANT_PRICE`; 401; 404 missing/unoffered product; 409 `PRODUCT_UNAVAILABLE`, `VARIANT_INACTIVE`, `CURRENCY_MISMATCH`, `INVENTORY_BALANCE_NOT_FOUND`, `INSUFFICIENT_STOCK`, `IDEMPOTENCY_KEY_REUSED`, or `IDEMPOTENCY_REQUEST_IN_PROGRESS`. The controller OpenAPI annotation lists `VARIANT_NOT_FOUND` under 404, but the current cart gateway throws `ValidationException` (400); follow runtime service behavior, not that annotation.
- **N-O:** Optional key, one-day retention. Same key+same body replays stored cart; same key+different body returns 409. Without a key, a network retry can add a duplicate line.
- **P:** Generate a key per user intent and reuse it only for that same body on retry. Do not submit price, tax, totals, or inventory claims.
- **Q:** `cart/api/CartController.java#add`, `AddCartItemRequest.java`, `CartService.java#add`, `CartIdempotency.java`; `src/test/java/com/smartcoffee/modules/cart/CartReservationHttpIT.java`; **READY WITH CONDITIONS**.

### PATCH `/api/v1/carts/{cartId}/items/{itemId}`

- **A-C:** Change quantity; `CartController#quantity`.
- **D-E:** BEARER; authentication only.
- **F-G:** Cart and item are locked/resolved under authenticated customer ownership; store scope inherited from cart.
- **H-I:** Bearer, JSON, optional UUID `Idempotency-Key`; path `cartId`, `itemId`.
- **J — `UpdateCartItemRequest`:** `{"quantity":2}`; quantity 1–99.
- **K-L:** `ApiResponse<CartResponse>`; **200**.
- **M:** 400 `VALIDATION_ERROR`; 401; 404 `RESOURCE_NOT_FOUND`/`CART_ITEM_NOT_FOUND`; 409 `CART_NOT_ACTIVE`, `CART_EXPIRED`, stock conflict, or idempotency conflict.
- **N-O:** Optional key, one-day retention; same key/body replays. Without a key, after a timeout refresh the cart before resubmitting to avoid applying a second quantity change.
- **P:** Treat `version` as response metadata; this endpoint does not accept a version field. Refresh cart after conflict.
- **Q:** `CartController.java#quantity`, `UpdateCartItemRequest.java`, `CartService.java#updateQuantity`; **READY WITH CONDITIONS**.

### PUT `/api/v1/carts/{cartId}/items/{itemId}/configuration`

- **A-C:** Configure variant/options; `CartController#configure`.
- **D-E:** BEARER; authentication only.
- **F-G:** Owned cart item; cart's store applies.
- **H-I:** Bearer, JSON, optional UUID `Idempotency-Key`; path `cartId`, `itemId`.
- **J — `ConfigureCartItemRequest`:** `{"variantId":"00000000-0000-4000-8000-000000000030","customizations":[{"groupId":"00000000-0000-4000-8000-000000000040","optionId":"00000000-0000-4000-8000-000000000050","quantity":1}]}`. No price fields. Send the full intended customization selection.
- **K-L:** `ApiResponse<CartResponse>`; **200**.
- **M:** 400 invalid/required/duplicate customization or `VARIANT_NOT_FOUND`/`VARIANT_PRODUCT_MISMATCH`/`INVALID_VARIANT_PRICE`; 401; 404 cart/item; 409 `VARIANT_INACTIVE`, unavailable/currency/stock/idempotency conflict.
- **N-O:** Optional key, one-day retention. Same key/body replays.
- **P:** **Contract discrepancy:** request Javadoc says null `variantId` means “no change,” but the service resolves/applies null as product-level configuration and clears the variant. Send the explicit selected variant; do not rely on null preserving it. `customizations` is validated as a complete selection, not a patch.
- **Q:** `CartController.java#configure`, `ConfigureCartItemRequest.java`, `CartService.java#configure`, `CartItem.java#applyConfiguration`; **READY WITH CONDITIONS**.

### DELETE `/api/v1/carts/{cartId}/items/{itemId}`

- **A-C:** Remove one line; `CartController#remove`.
- **D-E:** BEARER; authentication only.
- **F-G:** Owned active cart/item; cart store applies.
- **H-I:** Bearer; path `cartId`, `itemId`; no body/query.
- **J:** None.
- **K-L:** `ApiResponse<CartResponse>`; **200** (not 204).
- **M:** 401; 404 cart/item; 409 inactive/expired cart.
- **N-O:** No `Idempotency-Key`. Reservation release is idempotent internally, but a repeated removal can return not found; reconcile with GET current cart instead of blindly retrying.
- **P:** Invalidate cart cache and show server response.
- **Q:** `CartController.java#remove`, `CartService.java#remove`; **READY WITH CONDITIONS**.

### DELETE `/api/v1/carts/{cartId}/items`

- **A-C:** Clear cart; `CartController#clear`.
- **D-E:** BEARER; authentication only.
- **F-G:** Owned active cart; cart store applies.
- **H-I:** Bearer; path `cartId`; no body/query.
- **J:** None.
- **K-L:** `ApiResponse<CartResponse>`; **200**.
- **M:** 401; 404 cart; 409 inactive/expired cart.
- **N-O:** No `Idempotency-Key`; repeated side effects release active holds, but fetch current cart to reconcile an unknown response.
- **P:** Replace cached cart from response.
- **Q:** `CartController.java#clear`, `CartService.java#clear`; **READY WITH CONDITIONS**.

## 7. Promotion quote

### POST `/api/v1/carts/current/promotion/quote`

- **A-C:** Advisory quote against current cart; `CartController#promotionQuote`.
- **D-E:** BEARER; authentication only.
- **F-G:** Customer's own active cart for `storeId`; another store with no matching cart returns 404.
- **H-I:** Bearer, JSON; no path/query.
- **J — `CartPromotionQuoteRequest`:** `{"storeId":"00000000-0000-4000-8000-000000000010","promotionCode":"DOCS-DEMO-ONLY"}`. Only these two fields are accepted; unknown client money/identity fields are ignored.
- **K-L:** `ApiResponse<PromotionQuote>`; **200**, including ineligible quotes. Fields: `promotionId`, `code`, `name`, `eligible`, `reasonCode`, `eligibleSubtotal`, `discountAmount`, `currencyCode`, `affectedCartItemIds`, `promotionVersion`.
- **M:** 400 invalid/blank input; 401; 404 `STORE_NOT_FOUND`, `CART_NOT_FOUND`, missing customer profile; 409 `CART_NOT_ACTIVE`/`CART_EXPIRED`.
- **N-O:** Read-only evaluation; no redemption, no usage increment, no idempotency key. Safe to repeat but not a capacity reservation.
- **P:** Quote only the server-owned cart. Any cart mutation/catalog change invalidates the client's displayed quote; checkout recalculates eligibility, capacity, and discount. Product OR category targeting is per line; eligible subtotal excludes unmatched lines. Stable quote reasons are listed in `PromotionReasonCode`: `PROMOTION_NOT_FOUND`, `PROMOTION_NOT_ACTIVE`, `PROMOTION_NOT_STARTED`, `PROMOTION_EXPIRED`, `PROMOTION_STORE_NOT_ELIGIBLE`, `PROMOTION_CURRENCY_MISMATCH`, `PROMOTION_CUSTOMER_NOT_ELIGIBLE`, `PROMOTION_NO_ELIGIBLE_ITEMS`, `PROMOTION_MINIMUM_NOT_MET`, `PROMOTION_USAGE_LIMIT_REACHED`, `PROMOTION_CUSTOMER_LIMIT_REACHED`, `PROMOTION_INVALID_CONFIGURATION`.
- **Q:** `CartController.java#promotionQuote`, `CartPromotionQuoteRequest.java`, `CartPromotionQuoteService.java`, `PromotionQuote.java`, `PromotionQuoteService.java`; `src/test/java/com/smartcoffee/modules/promotion/PromotionQuoteHttpIT.java`; **READY WITH CONDITIONS**.

`POST /api/v1/promotions/validate` exists but is deprecated for customers, accepts client-supplied diagnostic data, and requires `promotion:read`. Do not use it. A quote does not promise that `WELCOME10` or any other live code is currently usable.

## 8. Checkout

### POST `/api/v1/orders`

- **A-C:** Create order from cart; `OrderController#create`.
- **D-E:** BEARER; authentication only.
- **F-G:** Authenticated customer's owned cart; store is derived from that cart and checked active.
- **H-I:** Bearer, JSON, **required UUID `Idempotency-Key`**; no path/query.
- **J — `CreateOrderRequest`:** `{"cartId":"00000000-0000-4000-8000-000000000060","fulfillmentType":"PICKUP","specialInstructions":"Call on arrival","promotionCode":"DOCS-DEMO-ONLY"}`. `cartId` required; `fulfillmentType` required and parsed as `DINE_IN`, `PICKUP`, or `DELIVERY`; `specialInstructions` max 500; `promotionCode` max 50. No scheduled-pickup field.
- **K-L:** `ApiResponse<OrderResponse>`; **201 Created**. `OrderResponse`: `orderId`, `orderNumber`, `status`, `paymentStatus`, `currencyCode`, `subtotal`, `discountAmount`, `taxAmount`, `deliveryFee`, `roundingAmount`, `totalAmount`, `totalQuantity`, `orderedAt`, `items`, `idempotentReplay`, `promotionId`, `promotionCode`, `promotionName`, `promotionType`, `promotionValue`, `promotionEligibleSubtotal`, `promotionDiscountAmount`, `promotionVersion`. `OrderItemResponse`: `orderItemId`, `productId`, `productName`, `quantity`, `lineSubtotal`, `lineDiscountAmount`, `lineTaxableAmount`, `lineTaxAmount`, `lineTotal`, `customizations`.
- **M:** 400 `VALIDATION_ERROR`/`MALFORMED_REQUEST`; 401; 404 `CART_NOT_FOUND`; 409 `CART_ALREADY_CHECKED_OUT`, `CART_NOT_ACTIVE`, `CART_EXPIRED`, `EMPTY_CART`, `PRICE_CHANGED`, `CURRENCY_MISMATCH`, `PRODUCT_UNAVAILABLE`, `INSUFFICIENT_STOCK`, `IDEMPOTENCY_KEY_REUSED`, `IDEMPOTENCY_REQUEST_IN_PROGRESS`, or a promotion rejection/revalidation code.
- **N-O:** Required key; idempotency record lasts 7 days, scoped to user and request body. Same key/body returns the stored order response (controller still responds 201); same key/different body is 409. After timeout, resend the **identical body with the same key**; do not create a new key until outcome is reconciled. The response's `idempotentReplay` is serialized as false initially and stored unchanged, so do not rely on it to detect a replay.
- **P:** Checkout revalidates product/variant/options and cart prices; transfers inventory reservation to an order hold (15-minute TTL); reserves promotion usage in the same transaction; calculates discount and then tax on the post-discount taxable amount. Totals and line snapshots are server-authoritative. `specialInstructions` is accepted and validated but **not read/persisted** by checkout. `deliveryFee` is currently set to zero; enum presence does not make DELIVERY a complete production workflow. The stored order source is currently `CUSTOMER_WEB`, and the customer response omits `storeId`, `fulfillmentType`, and variant snapshot fields. These are backend limitations, not mobile fields to fabricate.
- **Q:** `ordering/api/OrderController.java#create`, `CreateOrderRequest.java`, `OrderResponse.java`, `OrderItemResponse.java`, `ordering/application/OrderCheckoutService.java`, `OrderPricing.java`, `ordering/domain/Order.java#create`; `CheckoutPromotionHttpIT.java`, `OrderCheckoutConcurrencyIT.java`; **READY WITH CONDITIONS** for supported pickup/dine-in contract; **BLOCKED** for a customer DELIVERY journey until delivery fee/address/scheduling and fulfillment are implemented.

## 9. Payment

Payment statuses in source: `PENDING`, `PROCESSING`, `PAID`, `FAILED`, `EXPIRED`, `CANCELLED`. `GET /api/v1/payment-methods` requires authentication under current `SecurityConfig`; its list of active configured methods does not prove a provider is production-ready.

### GET `/api/v1/payment-methods`

- **A-C:** Active payment method reference; `PaymentMethodController#list`.
- **D-E:** BEARER; authentication only.
- **F-G:** No customer ownership; no store parameter.
- **H-I:** Bearer; no path/query/body.
- **J:** None.
- **K-L:** `ApiResponse<List<PaymentMethodResponse>>`; fields `paymentMethodId`, `code`, `name`, `type`; **200**.
- **M:** 401 (may be empty).
- **N-O:** Read-only, safe to retry.
- **P:** Treat configured methods as candidates only. Do not present Cash as a Mobile method, and do not treat KHQR listing as evidence of provider readiness.
- **Q:** `payment/api/PaymentMethodController.java#list`, `PaymentMethodResponse.java`, `SecurityConfig.java`; **READY WITH CONDITIONS**.

### POST `/api/v1/payments/khqr`

- **A-C:** Initiate KHQR payment; `PaymentController#khqr`.
- **D-E:** BEARER; authentication only at controller; service checks order ownership.
- **F-G:** Authenticated owner of `orderId`; store comes from that order.
- **H-I:** Bearer, JSON, required UUID `Idempotency-Key`; no path/query.
- **J — `KhqrPaymentRequest`:** `{"orderId":"00000000-0000-4000-8000-000000000070"}`.
- **K-L:** `ApiResponse<PaymentResponse>`; **200**. Fields: `paymentId`, `paymentReference`, `orderId`, `method`, `status`, `currencyCode`, `amount`, `amountReceived`, `changeAmount`, `providerReference`, `qrPayload`, `expiresAt`, `paidAt`, `failureCode`, `idempotentReplay`, `conversion`.
- **M:** 400 invalid request/key; 401; 404 payment/order; 409 `ORDER_ALREADY_PAID`, idempotency conflicts; production unconfigured-provider exception maps to 500 `INTERNAL_ERROR`.
- **N-O:** Required key, 7-day retention, user/body scoped; repeat same key/body returns stored response. Same key/different body conflicts. Use same key to recover an unknown initiation result.
- **P:** Local/test profile `MockKhqrPaymentGateway` returns literal `mock-khqr-payload` and mock verification; production `KhqrPaymentGateway` throws `UnsupportedOperationException("Configure real KHQR provider adapter")`. This is not a real provider. Do not ship/enable as a production payment flow, do not mark paid from QR display, and verify status only through backend provider verification.
- **Q:** `payment/api/PaymentController.java#khqr`, `KhqrPaymentRequest.java`, `PaymentApplicationService.java#createKhqr`, `infrastructure/payment/MockKhqrPaymentGateway.java`, `KhqrPaymentGateway.java`; `PaymentFailureIT.java`, `PaymentSettlementConcurrencyIT.java`; **BLOCKED** for production.

### POST `/api/v1/payments/{paymentId}/verify`

- **A-C:** Verify KHQR with provider; `PaymentController#verify`.
- **D-E:** BEARER; authentication only at controller; order ownership checked by service.
- **F-G:** Owner of payment's order; store inherited from order.
- **H-I:** Bearer; path `paymentId` UUID; no body/query/key.
- **J:** No request DTO/body.
- **K-L:** `ApiResponse<PaymentResponse>`; **200**; provider result can yield `PAID` or `FAILED`.
- **M:** 400 invalid UUID; 401; 404 payment/order; 409 `ORDER_ALREADY_PAID`/`PAYMENT_STATE_CONFLICT`; production provider may fail as 500 `INTERNAL_ERROR`.
- **N-O:** No Idempotency-Key. Already-PAID returns current payment; other statuses may call provider again. Retry only with known `paymentId` and according to provider policy.
- **P:** This calls backend verification; never set payment/order paid from a client flag, deep link, QR decode, or screenshot. There is **no GET payment-status endpoint**; unknown initiation outcome without a `paymentId` has no dedicated lookup/recovery route.
- **Q:** `PaymentController.java#verify`, `PaymentApplicationService.java#verifyKhqr`, `PaymentStatus.java`; **READY WITH CONDITIONS** in a provider-backed environment; current production profile is **BLOCKED**.

### POST `/api/v1/payments/cash` — restricted/staff-risk, not Mobile

- **A-C:** Cash settlement; `PaymentController#cash`.
- **D-E:** BEARER; source has **no staff permission check** in controller/service.
- **F-G:** Service loads an order owned by the authenticated user and verifies request `storeId` matches; that is not a staff authorization check.
- **H-I:** Bearer, JSON, required UUID `Idempotency-Key`; no path/query.
- **J — `CashPaymentRequest`:** DTO fields are `orderId`, `storeId`, `amountReceived`, `tenderCurrency`, deprecated optional `exchangeRate`. Do not integrate or expose this request in Customer Mobile.
- **K-L:** `ApiResponse<PaymentResponse>`; **200** when settlement succeeds.
- **M:** 400 invalid request; 401; 404 order; 409 `STORE_MISMATCH`, `ORDER_ALREADY_PAID`, `INSUFFICIENT_CASH_RECEIVED`, `RATE_STALE`, idempotency conflicts.
- **N-O:** Required key, 30-day retention; same key/body replays.
- **P:** The backend currently settles the owner’s order by calling `p.paid(...)` in this endpoint, and the route lacks a staff permission guard. This is a confirmed authorization/readiness blocker for customer Mobile and a backend risk to resolve before release. Do not infer this endpoint is staff-restricted just because Cash is a staff workflow.
- **Q:** `PaymentController.java#cash`, `CashPaymentRequest.java`, `PaymentApplicationService.java#cash`; `CashPaymentMultiCurrencyIT.java`; **BLOCKED** for Mobile.

**Not found:** `GET /api/v1/payments/{paymentId}` or any other customer payment-status GET route.

## 10. Customer orders and receipts

Order statuses: `AWAITING_PAYMENT`, `CONFIRMED`, `PREPARING`, `READY`, `COMPLETED`, `CANCELLED`. Payment statuses are listed above. Customer reads are self-scoped; a different customer's order is intentionally indistinguishable from missing (404). Store snapshots and variant fields may exist in persisted entities/items, but are not exposed by the customer response DTO listed here.

### GET `/api/v1/orders`

- **A-C:** Customer order history; `OrderController#list`.
- **D-E:** BEARER; authentication only.
- **F-G:** Own customer ID resolved from actor; no forgeable customer/store filter.
- **H-I:** Bearer; optional `page` default 0, `size` default 20, size capped at 50.
- **J:** No body.
- **K-L:** `ApiResponse<PaginatedResponse<OrderResponse>>`; **200**, newest first.
- **M:** 400 invalid pagination; 401; 404 customer profile absent.
- **N-O:** Read-only, safe to retry.
- **P:** Use page/size; parse `orderedAt` as UTC `Instant`; UI display in `Asia/Phnom_Penh`. Response includes promotion snapshots and server totals but not storeId/fulfillmentType/variant snapshot fields.
- **Q:** `ordering/api/OrderController.java#list`, `OrderQueryService.java#list`, `OrderMapper.java`; `CustomerOrderHistoryReceiptCommandsIT.java`; **READY**.

### GET `/api/v1/orders/{orderId}`

- **A-C:** Customer order detail; `OrderController#get`.
- **D-E:** BEARER; authentication only.
- **F-G:** Own customer's order; no client-supplied store scope.
- **H-I:** Bearer; path `orderId` UUID; no query/body.
- **J:** None.
- **K-L:** `ApiResponse<OrderResponse>` with fields in Checkout; **200**.
- **M:** 400 invalid UUID; 401; 404 `RESOURCE_NOT_FOUND` for missing or another customer's order.
- **N-O:** Read-only, safe to retry.
- **P:** Render only server-provided state/totals; order detail is not a payment-status recovery endpoint.
- **Q:** `ordering/api/OrderController.java#get`, `OrderQueryService.java#get`, `OrderMapper.java`; `OrderDetailHttpIT.java`; **READY**.

### GET `/api/v1/orders/{orderId}/receipt`

- **A-C:** Receipt list; `ReceiptController#receipt` (controller is in payment module).
- **D-E:** BEARER; owner customer, or staff with `order:admin-read` and store scope.
- **F-G:** Customer owner; non-owner customer receives 404. Staff exception is permission/store-scoped.
- **H-I:** Bearer; path `orderId`; no query/body.
- **J:** None.
- **K-L:** `ApiResponse<List<ReceiptResponse>>`; **200**, empty list if no settled payment. Fields: `receiptId`, `receiptNumber`, `paymentId`, `orderId`, `storeId`, `status`, `snapshot`, `issuedAt`, `createdAt`, `downloadUrl`, `mimeType`, `sizeBytes`, `checksum`, `failureReason`, `attempts`, `lastAttemptAt`.
- **M:** 400 invalid UUID; 401; 403 scoped staff denied; 404 missing/non-owned order.
- **N-O:** Read-only, safe to retry; request a fresh response for a fresh signed URL.
- **P:** Statuses are `PENDING`, `PROCESSING`, `FAILED`, `ISSUED`. `PENDING`/`PROCESSING` have no download URL. `FAILED` has a bounded safe reason (currently `RECEIPT_RENDERING_FAILED` or `RECEIPT_STORAGE_FAILED`). `ISSUED` has a short-lived signed URL (10-minute `SignedUrlService` default); response has no expiry field. `mimeType` is `text/plain`; renderer stores `.txt`, not PDF. Never construct MinIO URLs or expose object keys.
- **Q:** `payment/api/ReceiptController.java#receipt`, `ReceiptResponse.java`, `ReceiptQueryService.java`, `ReceiptProcessor.java`, `infrastructure/storage/SignedUrlService.java`; `src/test/java/com/smartcoffee/modules/payment/ReceiptHttpIT.java`; **READY WITH CONDITIONS**.

## 11. Notifications and loyalty

### GET `/api/v1/notifications`

- **A-C:** Notification inbox; `NotificationController#list`.
- **D-E:** BEARER; authentication only.
- **F-G:** Authenticated user's recipient records; no store scope.
- **H-I:** Bearer; optional `page` default 0, `size` 20, max 100.
- **J:** No body.
- **K-L:** `ApiResponse<PaginatedResponse<NotificationResponse>>`; **200**. Fields: `notificationRecipientId`, `notificationId`, `type`, `category`, `messageKey`, `templateArguments`, `actionUrl`, `priority`, `createdAt`, `readAt`.
- **M:** 400 invalid pagination; 401.
- **N-O:** Read-only, safe to retry.
- **P:** Use `notificationRecipientId` for mark-read, not `notificationId`. Resolve message keys/arguments in client only through approved localization logic.
- **Q:** `notification/api/NotificationController.java#list`, `NotificationResponse.java`, `NotificationQueryService.java#list`; **READY**.

### GET `/api/v1/notifications/unread-count`

- **A-C:** Unread count; `NotificationController#unread`.
- **D-E:** BEARER; authentication only.
- **F-G:** Authenticated user's recipient rows; no store scope.
- **H-I:** Bearer; no body/path/query.
- **J:** None.
- **K-L:** `ApiResponse<UnreadCountResponse>` (`unreadCount`); **200**.
- **M:** 401.
- **N-O:** Read-only, safe to retry.
- **P:** Treat count as a snapshot; refresh after read actions or inbox refresh.
- **Q:** `NotificationController.java#unread`, `UnreadCountResponse.java`; **READY**.

### PATCH `/api/v1/notifications/{id}/read`

- **A-C:** Mark one notification read; `NotificationController#read`.
- **D-E:** BEARER; authentication only.
- **F-G:** `id` is the caller's `notificationRecipientId`; no store scope.
- **H-I:** Bearer; path UUID; no body/query.
- **J:** None.
- **K-L:** `ApiResponse<Void>` with `data: null`; **200** (not 204).
- **M:** 400 invalid UUID; 401; 404 `RESOURCE_NOT_FOUND` for non-owned/missing recipient.
- **N-O:** No idempotency header. Repeated read is a state-setting action; refresh inbox/count on an uncertain response.
- **P:** Do not confuse `notificationId` with recipient ID.
- **Q:** `NotificationController.java#read`, `NotificationQueryService.java#read`; **READY**.

### PATCH `/api/v1/notifications/read-all`

- **A-C:** Mark all caller notifications read; `NotificationController#readAll`.
- **D-E:** BEARER; authentication only.
- **F-G:** Caller-scoped; no store scope.
- **H-I:** Bearer; no body/path/query.
- **J:** None.
- **K-L:** `ApiResponse<Void>` with `data: null`; **200**.
- **M:** 401.
- **N-O:** No idempotency header; repeating the operation is safe in effect.
- **P:** Refresh inbox and unread count.
- **Q:** `NotificationController.java#readAll`, `NotificationQueryService.java#readAll`; **READY**.

**Push:** No customer device-token registration endpoint was found in the inspected controllers. Push registration is **DEFERRED / NOT FOUND**; do not invent a route.

### GET `/api/v1/customers/me/loyalty`

- **A-C:** Loyalty account read; `LoyaltyController#get`.
- **D-E:** BEARER; authentication only.
- **F-G:** Resolved caller customerId; no store scope.
- **H-I:** Bearer; no body/path/query.
- **J:** None.
- **K-L:** `ApiResponse<LoyaltyAccountResponse>` fields `accountId`, `customerId`, `availablePoints`, `reservedPoints`, `lifetimeEarnedPoints`, `lifetimeRedeemedPoints`, `version`; **200**.
- **M:** 401; 404 `RESOURCE_NOT_FOUND` if no loyalty account exists.
- **N-O:** Read-only, safe to retry.
- **P:** Points are read-only here. No tiers, redemption, wallet, top-up, or conversion API is exposed.
- **Q:** `loyalty/api/LoyaltyController.java#get`, `LoyaltyAccountResponse.java`, `LoyaltyQueryService.java#get`; **READY WITH CONDITIONS** (account may not exist).

## 12. Source and test index

Primary source: `src/main/java/com/smartcoffee`. Relevant contract tests found in `src/test/java/com/smartcoffee/modules`: `auth/CustomerRegistrationAndSecurityIT.java`, `catalog/ChannelCatalogHttpIT.java`, `cart/CartReservationHttpIT.java`, `promotion/PromotionQuoteHttpIT.java`, `ordering/CheckoutPromotionHttpIT.java`, `ordering/CheckoutConversionHttpIT.java`, `ordering/OrderDetailHttpIT.java`, `ordering/CustomerOrderHistoryReceiptCommandsIT.java`, `payment/CashPaymentMultiCurrencyIT.java`, `payment/PaymentFailureIT.java`, `payment/PaymentSettlementConcurrencyIT.java`, and `payment/ReceiptHttpIT.java`. These tests were inspected, not run as part of this documentation-only task.

`docs/api/full-stack-mvp.md` was reviewed as existing API documentation. This mobile reference gives precedence to the current controller/DTO/security/service code where the handoff does not cover these mobile contracts. Staff-management controllers are intentionally excluded.
