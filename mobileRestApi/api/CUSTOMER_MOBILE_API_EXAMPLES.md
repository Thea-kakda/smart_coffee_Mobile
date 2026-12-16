# Customer Mobile API Examples (Dart)

These are **illustrative native-Flutter examples**, not production code and not added to the Flutter source. The existing Mobile project has no networking dependency; this example uses Dart's `dart:io` `HttpClient` for Android/iOS. It is not for Flutter Web. Production code still needs an approved cookie-capable session client, typed DTOs, cancellation, logging redaction, and tests. The example uses no persisted token and no client-calculated totals.

Set `API_BASE_URL` per build environment, for example `https://api.example.invalid`, without credentials, query, or fragment. Existing Mobile environment validation is in `lib/app/config/app_environment.dart`.

```dart
import 'dart:convert';
import 'dart:io';

typedef JsonObject = Map<String, Object?>;

final class ApiFailure implements Exception {
  const ApiFailure(this.statusCode, this.code, this.message, this.requestId);
  final int statusCode;
  final String code;
  final String message;
  final String? requestId;

  @override
  String toString() => 'ApiFailure($statusCode, $code): $message';
}

JsonObject jsonObject(Object? value) {
  if (value is Map<String, Object?>) return value;
  throw const FormatException('Expected a JSON object.');
}

JsonObject decodeSuccessEnvelope(String body) {
  final envelope = jsonObject(jsonDecode(body));
  if (envelope['success'] != true || !envelope.containsKey('data')) {
    throw const FormatException('Invalid success envelope.');
  }
  return envelope;
}

ApiFailure decodeApiFailure(int statusCode, String body) {
  if (statusCode == 401 && body.trim().isEmpty) {
    return const ApiFailure(
      401,
      'UNAUTHENTICATED',
      'Authentication is required.',
      null,
    );
  }
  try {
    final envelope = jsonObject(jsonDecode(body));
    final error = jsonObject(envelope['error']);
    return ApiFailure(
      statusCode,
      error['code'] as String? ?? 'HTTP_$statusCode',
      error['message'] as String? ?? 'Request failed.',
      envelope['requestId'] as String?,
    );
  } on FormatException {
    return ApiFailure(
      statusCode,
      'MALFORMED_ERROR_RESPONSE',
      'The server returned an unreadable error response.',
      null,
    );
  } on TypeError {
    return ApiFailure(
      statusCode,
      'MALFORMED_ERROR_RESPONSE',
      'The server returned an unreadable error response.',
      null,
    );
  }
}

final class MobileApi {
  MobileApi({
    required String baseUrl,
    required this.accessToken,
    HttpClient? httpClient,
  }) : _baseUri = Uri.parse(baseUrl),
       _httpClient = httpClient ?? HttpClient();

  final Uri _baseUri;
  final HttpClient _httpClient;

  // Keep this only in the session/repository memory. Never write it to
  // SharedPreferences, logs, analytics, or a request body.
  String? accessToken;

  Future<Object?> request(
    String method,
    String path, {
    Map<String, String> query = const {},
    JsonObject? body,
    bool authenticated = true,
    String? idempotencyKey,
  }) async {
    final uri = _baseUri.resolve(path).replace(queryParameters: query);
    final request = await _httpClient.openUrl(method, uri)
        .timeout(const Duration(seconds: 15));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    if (authenticated && accessToken != null) {
      request.headers.set(
        HttpHeaders.authorizationHeader,
        'Bearer $accessToken',
      );
    }
    if (idempotencyKey != null) {
      request.headers.set('Idempotency-Key', idempotencyKey);
    }

    final response = await request.close().timeout(
      const Duration(seconds: 15),
    );
    final text = await utf8.decoder.bind(response).join();
    if (response.statusCode == 204) {
      return <String, Object?>{};
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw decodeApiFailure(response.statusCode, text);
    }
    try {
      return decodeSuccessEnvelope(text)['data'];
    } on FormatException {
      rethrow;
    } on TypeError {
      throw const FormatException('Malformed API response data.');
    }
  }
}

// Configure at build time, e.g.
// flutter run --dart-define=API_BASE_URL=https://api.example.invalid
const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  if (apiBaseUrl.isEmpty) {
    throw StateError('Set API_BASE_URL for this build environment.');
  }
}
```

`ApiFailure.code` values such as `MALFORMED_ERROR_RESPONSE` are client-side labels, not backend error codes. In production, catch `SocketException`, `TimeoutException`, TLS errors, and `FormatException` separately; preserve the distinction between transport failure and HTTP 401. The simple example's `HttpClient` does not implement native cookie persistence, refresh single-flight, or automatic retry.

## 1. Success/error envelope handling

`decodeSuccessEnvelope` unwraps no endpoint-specific model; production code should replace `JsonObject` with DTO decoders. `decodeApiFailure` handles the bare 401 and the common error envelope. For 204, do not parse JSON.

## 2. Bearer authorization

`MobileApi.accessToken` is an in-memory field. An authenticated request gets `Authorization: Bearer ...`; public routes below pass `authenticated: false`. Never add a token to the URL or body.

## 3. Public Store list request

```dart
final storePage = await api.request(
  'GET',
  '/api/v1/stores',
  query: const {'search': '', 'page': '0', 'size': '20'},
  authenticated: false,
);
```

Response `data` is `{items, pagination}`. `StoreResponse.open` is currently hard-coded by backend code; do not display it as verified store hours.

## 4. CUSTOMER_APP catalog request

```dart
final catalogPage = await api.request(
  'GET',
  '/api/v1/app/stores/00000000-0000-4000-8000-000000000010/catalog',
  query: const {
    'search': 'latte',
    'categoryId': '00000000-0000-4000-8000-000000000080',
    'availableOnly': 'true',
    'page': '0',
    'size': '20',
  },
  authenticated: false,
);
```

Do not replace `/api/v1/app/` with Customer Web `/api/v1/stores/` catalog routes.

## 5. Add a cart item

```dart
final cart = await api.request(
  'POST',
  '/api/v1/carts/current/items',
  idempotencyKey: '10000000-0000-4000-8000-000000000001',
  body: <String, Object?>{
    'storeId': '00000000-0000-4000-8000-000000000010',
    'productId': '00000000-0000-4000-8000-000000000020',
    'variantId': '00000000-0000-4000-8000-000000000030',
    'quantity': 1,
    'note': null,
    'customizations': <JsonObject>[
      <String, Object?>{
        'groupId': '00000000-0000-4000-8000-000000000040',
        'optionId': '00000000-0000-4000-8000-000000000050',
        'quantity': 1,
      },
    ],
  },
);
```

All UUIDs above are illustrative. No price/subtotal/tax/total is sent. Reuse an idempotency key only for retrying the exact same user action/body; generate a new UUID for a new add action.

## 6. Promotion quote

```dart
final quote = await api.request(
  'POST',
  '/api/v1/carts/current/promotion/quote',
  body: <String, Object?>{
    'storeId': '00000000-0000-4000-8000-000000000010',
    'promotionCode': 'DOCS-DEMO-ONLY',
  },
);
```

The example code is disposable and is not promised to exist. The response is advisory, may be ineligible with a reason code, and does not reserve a promotion.

## 7. Checkout with `Idempotency-Key`

```dart
const checkoutKey = '20000000-0000-4000-8000-000000000001';
final order = await api.request(
  'POST',
  '/api/v1/orders',
  idempotencyKey: checkoutKey,
  body: <String, Object?>{
    'cartId': '00000000-0000-4000-8000-000000000060',
    'fulfillmentType': 'PICKUP',
    'promotionCode': 'DOCS-DEMO-ONLY',
  },
);
```

Checkout requires a UUID idempotency key. If the response is unknown, retry with the **same key and exact same body**, not a new key. `specialInstructions` is accepted but currently not persisted. No scheduled pickup field exists.

## 8. Order detail

```dart
final orderDetail = await api.request(
  'GET',
  '/api/v1/orders/00000000-0000-4000-8000-000000000070',
);
```

The endpoint returns the caller's own `OrderResponse`; another customer's ID yields 404. Parse `orderedAt` as UTC before local display conversion.

## 9. Receipt

```dart
final receipts = await api.request(
  'GET',
  '/api/v1/orders/00000000-0000-4000-8000-000000000070/receipt',
);
```

`data` is a list. It may be empty or contain `PENDING`, `PROCESSING`, `FAILED`, or `ISSUED`. Only an issued receipt includes a short-lived signed `downloadUrl`; use that exact URL and `mimeType` returned by the backend. The current artifact is `text/plain`, not a PDF.

## Production notes

- These snippets do not add a package to `pubspec.yaml`; the sample uses only Dart SDK libraries.
- The current Flutter project has a session contract/envelope foundation but no production network client, secure token persistence, cookie implementation, or backend request integration in Phase 1A. Keep the examples separate from `lib/`.
- The sample does not retry commands automatically. For checkout/payment, the backend key is part of recovery. For reads, an implementation may retry once under an explicit timeout policy.
- Never persist refresh tokens in SharedPreferences. Native refresh-cookie handling must be designed with the backend's HttpOnly cookie contract.
