# គោលការណ៍ភ្ជាប់ REST API សម្រាប់ SMART Coffee Mobile

ឯកសារនេះសម្រាប់ Flutter/Dart developer ដែលកំពុងរៀនភ្ជាប់កម្មវិធីទៅ Spring Boot backend។ ឈ្មោះបច្ចេកទេសសំខាន់ៗទុកជាភាសាអង់គ្លេស ដើម្បីអាចស្វែងរកក្នុង source code បាន។

## 1. REST API ជាអ្វី?

REST API គឺជាវិធីឱ្យកម្មវិធីពីរផ្លាស់ប្តូរទិន្នន័យតាម HTTP។ ក្នុងប្រព័ន្ធ SMART Coffee, Flutter ផ្ញើ request ទៅ Spring Boot ហើយទទួល response ជា JSON។ Backend ជាអ្នកគ្រប់គ្រងសិទ្ធិ តម្លៃ ស្តុក ការបញ្ចុះតម្លៃ ការបញ្ជាទិញ និងស្ថានភាពទូទាត់។ Flutter មិនត្រូវធ្វើជាប្រភពទិន្នន័យចម្បងសម្រាប់រឿងទាំងនេះទេ។

## 2. Endpoint និង HTTP method

**Endpoint** គឺជាផ្លូវ និងសកម្មភាពជាក់លាក់មួយនៅលើ backend។ ឧទាហរណ៍ `GET /api/v1/stores` គឺសម្រាប់អានហាងដែលសកម្ម។

| Method | អត្ថន័យសម្រាប់ Mobile | SMART Coffee ឧទាហរណ៍ |
|---|---|---|
| `GET` | អានទិន្នន័យ មិនស្នើបង្កើតការផ្លាស់ប្ដូរអាជីវកម្ម | `GET /api/v1/orders` |
| `POST` | បង្កើត/ដំណើរការសកម្មភាពថ្មី ឬស្នើ action | `POST /api/v1/carts/current/items` |
| `PUT` | ដាក់តម្លៃជំនួស ឬ update resource; ត្រូវពិនិត្យ semantics របស់ endpoint | `PUT /api/v1/customers/me` ជា full replacement |
| `PATCH` | កែប្រែផ្នែកខ្លះនៃ resource | `PATCH /api/v1/carts/{cartId}/items/{itemId}` ប្ដូរ quantity |
| `DELETE` | លុប/ដក resource ឬធាតុចេញ | `DELETE /api/v1/carts/{cartId}/items/{itemId}` |

កុំសន្មត់ថា `PUT` ទាំងអស់មានន័យដូចគ្នា។ `PUT /users/me` ទុក field ដែលមិនបានផ្ញើឱ្យដដែល ប៉ុន្តែ `PUT /customers/me` ជំនួស field ទាំងអស់ ហើយ boolean ដែលមិនបានផ្ញើនឹងក្លាយជា `false`។

## 3. Request, Response និង JSON

**Request** គឺទិន្នន័យ/headers ដែល Flutter ផ្ញើ។ **Response** គឺ status និងទិន្នន័យដែល backend ត្រឡប់មក។ JSON មាន key/value ដែលអាចផ្ទុក string, number, boolean, list និង object។

ឧទាហរណ៍ Add Cart request ប្រើ fields ពិត៖

```json
{
  "storeId": "00000000-0000-4000-8000-000000000010",
  "productId": "00000000-0000-4000-8000-000000000020",
  "quantity": 1,
  "customizations": []
}
```

Backend ពិនិត្យ product, variant, customization, availability និង stock ម្តងទៀត។ កុំបន្ថែម field `subtotal`, `tax`, ឬ `total` ទៅ request ព្រោះ API មិនទទួលតម្លៃទាំងនោះពី client ជាប្រភពសម្រេច។

## 4. JWT Bearer token និង refresh cookie

ក្រោយ Login, `AuthResponse` មាន `accessToken`។ Request ដែលត្រូវការ authentication ផ្ញើ header៖

```text
Authorization: Bearer <access-token>
```

Access token រក្សាទុកក្នុង memory ពេល app កំពុងដំណើរការ។ Refresh token មិនមានក្នុង JSON ទេ; backend ផ្ញើវាជា `HttpOnly` cookie `refresh_token` ដែលមាន path `/api/v1/auth`។ `HttpOnly` មានន័យថា JavaScript/app code មិនគួរអាន token នេះ។ Native Flutter ត្រូវការការគ្រប់គ្រង cookie តាម platform/client ដែលបានអនុម័ត។ កុំរក្សាទុក refresh token ក្នុង SharedPreferences។

Refresh token ត្រូវបានប្ដូររាល់ពេល refresh។ ដូច្នេះ request refresh ច្រើនក្នុងពេលតែមួយអាចប្រើ cookie ចាស់ ហើយធ្វើឱ្យ session បាត់បង់បាន។ ប្រើ **single-flight refresh**: មាន refresh មួយកំពុងដំណើរការ ហើយ request ផ្សេងចាំលទ្ធផលនោះ។ បន្ទាប់ពី refresh ជោគជ័យ អាច retry original request មួយដងប៉ុណ្ណោះ។

**ស្ថានភាព backend បច្ចុប្បន្ន៖ M1 authentication security remediation នៅតែ BLOCKED។** Source មិនបដិសេធ disabled user ឬ locked credential នៅពេល refresh ទេ; ការបង្កើន failed-login counter និងការដក token family ពេល reuse ក៏ស្ថិតក្នុង transaction ដែលបញ្ចប់ដោយ `UnauthorizedException` ដូច្នេះមិនអាចធានាថាវា persist បាន។ មិនឃើញ concurrent-rotation lock/version guard ទេ។ Native Flutter cookie/session device proof នៅតែ **PENDING** ហើយខុសពីការកែសុវត្ថិភាព backend។ មើលតារាង M1 ក្នុង `CUSTOMER_MOBILE_API_SECURITY.md` មុនអនុវត្ត session flow។

## 5. API envelope និង HTTP status

Success response ជាទូទៅមាន `success`, `data`, `requestId`, `timestamp`។ Error envelope មាន `success:false`, `error.code`, `error.message`, `error.details`, `requestId`, `timestamp`។ ប៉ុន្តែ Spring Security អាចឆ្លើយ 401 ដោយ body ទទេ។ `204 No Content` ក៏គ្មាន JSON ដែរ ដូច្នេះពិនិត្យ status មុន parse body។

ឧទាហរណ៍៖

- `200`: បានអាន/កែប្រែជោគជ័យ។
- `201`: បង្កើត Order ជោគជ័យ; មិនមានន័យថាបានទូទាត់ប្រាក់។
- `204`: Logout ជោគជ័យ គ្មាន body។
- `400`: request/validation ខុស។
- `401`: session មិនមាន/ផុតកំណត់; អាច body ទទេ។
- `403`: មាន session តែគ្មាន permission/scope។
- `404`: resource មិនមាន ឬមិនមែនជារបស់ customer នោះ។
- `409`: state/price/stock/idempotency conflict; ត្រូវយក state ថ្មីពី backend។
- `500`: backend error; ប្រើ `requestId` សម្រាប់តាមដាន។

ការផ្ដាច់បណ្ដាញ ឬ timeout មិនមែនជា 401 ទេ។ វាមានន័យថា client មិនទាន់ដឹងថា backend បានទទួល command ឬអត់។

## 6. UUID, Pagination និង Idempotency-Key

**UUID** គឺ identifier ដូចជា `storeId`, `cartId`, `orderId`, `customerId`; ទាំងនេះមិនអាចប្រើជំនួសគ្នាបានទេ។ `userId` ជា identity; `customerId` ជា profile/ownership anchor។

List API ប្រើ page ដែលចាប់ផ្ដើ့ពី `0`. Response `pagination` មាន `page`, `size`, `totalElements`, `totalPages`, `first`, `last`។ ប្រើទំហំអតិបរមាដែល endpoint អនុញ្ញាត។

`Idempotency-Key` ជា UUID សម្រាប់ការពារការបង្កើត command ស្ទួនពេល retry។ Checkout និង payment creation ត្រូវមាន key។ បើ timeout កើតឡើង សូមផ្ញើ body ដដែល និង key ដដែល។ កុំបង្កើត key ថ្មី រហូតទាល់តែបានដឹងលទ្ធផលដើម។ Key ដដែលជាមួយ body ខុសអាចត្រឡប់ `409 IDEMPOTENCY_KEY_REUSED`។

## 7. តម្លៃ និងការគ្រប់គ្រងទិន្នន័យ

**Backend-authoritative pricing** មានន័យថា backend គណនាតម្លៃ variant, customization, discount, tax និង total។ Flutter អាចបង្ហាញតម្លៃដែល backend ផ្ញើ ប៉ុន្តែមិនអាចសម្រេចតម្លៃចុងក្រោយបានទេ។ Cart និង Checkout ពិនិត្យតម្លៃ/ស្តុកឡើងវិញ។

Flutter មិនត្រូវភ្ជាប់ដោយផ្ទាល់ទៅ PostgreSQL ទេ ព្រោះវានឹងបិទបាំងការត្រួតពិនិត្យសិទ្ធិ និងចម្លង business rules ទៅក្នុង client។ ប្រើ REST API ដើម្បីឱ្យ backend អនុវត្ត ownership, store scope, validation និង transaction។

`GET /api/v1/carts/current/promotion/quote` គ្រាន់តែជាការប៉ាន់ប្រមាណ eligibility។ វាមិនបង្កើត redemption ឬចាប់យក usage limit ទេ។ Checkout គណនាឡើងវិញ ដូច្នេះ quote មិនមែនជាការសន្យាថា discount នឹងត្រូវបានអនុវត្តឡើយ។

QR code គ្រាន់តែជាព័ត៌មានសម្រាប់បង់ប្រាក់។ ការបង្ហាញ QR មិនស្មើនឹងទូទាត់ជោគជ័យទេ។ Backend ត្រូវ verify ជាមួយ payment provider ហើយត្រឡប់ status ដែលបានផ្ទៀងផ្ទាត់។ បច្ចុប្បន្ន production KHQR provider មិនទាន់ configured; mock KHQR មិនមែន provider ពិតទេ។

## 8. ឧទាហរណ៍ Smart Coffee ដែលត្រូវចងចាំ

1. Store list អាចឱ្យជ្រើសសាខា ប៉ុន្តែ field `open` បច្ចុប្បន្ន hard-coded `true`; កុំប្រើវាជាម៉ោងបើកហាង។
2. Customer Mobile ត្រូវប្រើ `CUSTOMER_APP` catalog route `/api/v1/app/stores/.../catalog`; កុំប្រើ Customer Web/POS route ជំនួស។
3. Cart response ជាប្រភពតម្លៃបច្ចុប្បន្ន; កុំបញ្ជូន subtotal ឬ total ពី Flutter។
4. Checkout ទទួល `specialInstructions` ប៉ុន្តែ source បច្ចុប្បន្នមិនរក្សាទុក field នេះ។ កុំប្រាប់អតិថិជនថាបុគ្គលិកនឹងឃើញវា។
5. Customer Mobile មិនត្រូវប្រើ Cash endpoint; បច្ចុប្បន្ន endpoint មិនបានពិនិត្យ staff permission។
6. Receipt បច្ចុប្បន្នជា `text/plain`; ប្រើ `downloadUrl` ដែល backend ផ្ញើ ហើយកុំបង្កើត MinIO URL ដោយខ្លួនឯង។

សូមមើល `CUSTOMER_MOBILE_API_REFERENCE.md` សម្រាប់ routes/DTOs និង `CUSTOMER_MOBILE_API_SECURITY.md` សម្រាប់ ownership/security matrix។
