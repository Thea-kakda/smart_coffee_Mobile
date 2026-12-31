import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/app/config/app_environment.dart';
import 'package:smart_coffee_mobile/core/api/authenticated_api_client.dart';
import 'package:smart_coffee_mobile/core/api/paginated_response.dart';
import 'package:smart_coffee_mobile/features/menu/data/remote_catalog_repository.dart';
import 'package:smart_coffee_mobile/features/menu/domain/catalog_models.dart';
import 'package:smart_coffee_mobile/features/session/application/session_coordinator.dart';
import 'package:smart_coffee_mobile/features/session/data/auth_api_service.dart';
import 'package:smart_coffee_mobile/features/session/data/native_refresh_session_adapter.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_failure.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_models.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_repository.dart';
import 'package:smart_coffee_mobile/features/store/application/selected_store_context.dart';
import 'package:smart_coffee_mobile/features/store/data/remote_store_repository.dart';
import 'package:smart_coffee_mobile/features/store/domain/store_models.dart';

class _StubHttpAdapter implements HttpClientAdapter {
  _StubHttpAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options);
}

class _StubAuthRepository implements AuthRepository {
  @override
  Future<AuthResponse> login(LoginRequest request) async =>
      const AuthResponse(
        accessToken: 'test-access-token',
        userId: 'user-1',
        fullName: 'Test User',
        email: 'a@example.com',
        preferredLanguage: 'en',
      );

  @override
  Future<UserResponse> currentUser(String accessToken) async =>
      const UserResponse(
        userId: 'user-1',
        fullName: 'Test User',
        email: 'a@example.com',
        preferredLanguage: 'en',
        status: 'ACTIVE',
      );

  @override
  Future<AuthResponse> refresh() =>
      Future<AuthResponse>.error(
        const AuthFailure(code: 'AUTH_UNAUTHORIZED', statusCode: 401),
      );

  @override
  Future<bool> hasRefreshSession() async => false;

  @override
  Future<void> clearRefreshSession() async {}

  @override
  Future<void> logout({String? refreshToken}) async {}

  @override
  void cancelPrivateRequests() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<AuthenticatedApiClient> _makeApiClient(
  Future<ResponseBody> Function(RequestOptions options) handler,
) async {
  final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8080'));
  dio.httpClientAdapter = _StubHttpAdapter(handler);
  final env =
      AppEnvironment.validate(
        apiBaseUrl: 'http://127.0.0.1:8080',
        environmentName: 'development',
        releaseMode: false,
        allowedDebugHttpHosts: const {'127.0.0.1'},
      ).environment!;
  final session = SessionCoordinator(_StubAuthRepository());
  await session.login(
    const LoginRequest(email: 'a@example.com', password: 'password'),
  );
  final authApi = AuthApiService(
    environment: env,
    refreshSession: NativeRefreshSessionAdapter(),
    dio: dio,
  );
  return AuthenticatedApiClient(session: session, authApi: authApi);
}

ResponseBody _jsonBody(int statusCode, Object? data) {
  return ResponseBody.fromString(
    data is String ? data : jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

void main() {
  group('DTO parsing', () {
    test('StoreResponse.fromJson parses valid store payload', () {
      final store = StoreResponse.fromJson({
        'storeId': 'store-1',
        'storeCode': 'PP-01',
        'storeName': 'Phnom Penh Central',
        'address': 'St 123',
        'phone': '+855 12 345 678',
        'timezone': 'Asia/Phnom_Penh',
        'defaultCurrency': 'USD',
        'defaultLanguage': 'en',
        'open': true,
        'active': true,
      });

      expect(store.storeId, 'store-1');
      expect(store.storeCode, 'PP-01');
      expect(store.storeName, 'Phnom Penh Central');
      expect(store.open, isTrue);
      expect(store.active, isTrue);
    });

    test('CategoryResponse.fromJson parses valid category payload', () {
      final category = CategoryResponse.fromJson({
        'categoryId': 'cat-1',
        'parentCategoryId': null,
        'code': 'ESPRESSO',
        'name': 'Espresso',
        'description': 'Hot & iced espresso',
        'imageUrl': 'https://cdn.example.com/cat.png',
        'displayOrder': 1,
      });

      expect(category.categoryId, 'cat-1');
      expect(category.parentCategoryId, isNull);
      expect(category.code, 'ESPRESSO');
      expect(category.displayOrder, 1);
    });

    test('ProductSummaryResponse.fromJson parses valid summary payload', () {
      final summary = ProductSummaryResponse.fromJson({
        'productId': 'prod-1',
        'productCode': 'LATTE-01',
        'categoryId': 'cat-1',
        'categoryName': 'Espresso',
        'name': 'Iced Latte',
        'description': 'Double shot espresso with milk',
        'imageUrl': null,
        'price': 3.5,
        'currencyCode': 'USD',
        'available': true,
        'preparationMinutes': 4,
        'customizable': true,
        'visible': true,
        'orderable': true,
        'inStock': true,
        'manualState': 'AUTO',
        'reasonCodes': <String>[],
      });

      expect(summary.productId, 'prod-1');
      expect(summary.price, 3.5);
      expect(summary.currencyCode, 'USD');
      expect(summary.orderable, isTrue);
      expect(summary.imageUrl, isNull);
    });

    test('ProductDetailsResponse.fromJson parses variants and options', () {
      final detail = ProductDetailsResponse.fromJson({
        'productId': 'prod-1',
        'productCode': 'LATTE-01',
        'categoryId': 'cat-1',
        'categoryName': 'Espresso',
        'name': 'Iced Latte',
        'description': 'Double shot espresso with milk',
        'imageUrl': 'https://cdn.example.com/latte.png',
        'price': 3.5,
        'currencyCode': 'USD',
        'available': true,
        'preparationMinutes': 4,
        'customizationGroups': [
          {
            'groupId': 'grp-1',
            'code': 'SUGAR',
            'name': 'Sugar Level',
            'selectionType': 'SINGLE',
            'required': true,
            'minimumSelections': 1,
            'maximumSelections': 1,
            'defaultOptionId': 'opt-1',
            'options': [
              {
                'optionId': 'opt-1',
                'code': '50',
                'name': '50% Sugar',
                'additionalPrice': 0,
                'available': true,
                'isDefault': true,
              },
            ],
          },
        ],
        'visible': true,
        'orderable': true,
        'inStock': true,
        'manualState': 'AUTO',
        'reasonCodes': <String>[],
        'variants': [
          {
            'variantId': 'var-1',
            'code': 'LARGE',
            'name': 'Large',
            'price': 4.25,
            'currencyCode': 'USD',
            'active': true,
            'orderable': true,
            'inStock': true,
            'reasonCodes': <String>[],
          },
        ],
        'optionAvailability': [
          {
            'groupId': 'grp-1',
            'code': 'SUGAR',
            'name': 'Sugar Level',
            'required': true,
            'selectionType': 'SINGLE',
            'minimumSelections': 1,
            'maximumSelections': 1,
            'atLeastOneValidSelection': true,
            'values': [
              {
                'optionId': 'opt-1',
                'code': '50',
                'name': '50% Sugar',
                'priceDelta': 0,
                'selectable': true,
                'available': true,
                'reasonCodes': <String>[],
              },
            ],
          },
        ],
      });

      expect(detail.variants.length, 1);
      expect(detail.variants.first.price, 4.25);
      expect(detail.customizationGroups.first.options.first.isDefault, isTrue);
      expect(detail.optionAvailability.first.atLeastOneValidSelection, isTrue);
    });

    test('PaginatedResponse.fromJson parses items and pagination metadata', () {
      final page = PaginatedResponse<StoreResponse>.fromJson({
        'items': [
          {
            'storeId': 'store-1',
            'storeCode': 'PP-01',
            'storeName': 'Phnom Penh Central',
            'open': true,
            'active': true,
          },
        ],
        'pagination': {
          'page': 0,
          'size': 20,
          'totalElements': 1,
          'totalPages': 1,
          'first': true,
          'last': true,
        },
      }, decodeItem: StoreResponse.fromJson);

      expect(page.items.length, 1);
      expect(page.pagination.totalElements, 1);
      expect(page.pagination.last, isTrue);
    });
  });

  group('SelectedStoreContext', () {
    test('tracks selected store and increments epoch on store switch', () {
      final context = SelectedStoreContext();
      expect(context.hasSelectedStore, isFalse);
      expect(context.selectionEpoch, 0);

      const storeA = StoreResponse(
        storeId: 'store-a',
        storeCode: 'A',
        storeName: 'Store A',
        open: true,
        active: true,
      );
      const storeB = StoreResponse(
        storeId: 'store-b',
        storeCode: 'B',
        storeName: 'Store B',
        open: true,
        active: true,
      );

      context.selectStore(storeA);
      expect(context.hasSelectedStore, isTrue);
      expect(context.selectedStoreId, 'store-a');
      expect(context.selectionEpoch, 1);

      context.selectStore(storeB);
      expect(context.selectedStoreId, 'store-b');
      expect(context.selectionEpoch, 2);

      context.clearStore();
      expect(context.hasSelectedStore, isFalse);
      expect(context.selectionEpoch, 3);
    });
  });

  group('Remote repositories & error mapping', () {
    test('RemoteCategoryRepository fetches categories', () async {
      final repo = RemoteCategoryRepository(
        apiClient: await _makeApiClient((options) async {
          expect(options.method, 'GET');
          expect(options.uri.path, '/api/v1/categories');
          return _jsonBody(200, {
            'success': true,
            'data': [
              {
                'categoryId': 'cat-1',
                'code': 'COFFEE',
                'name': 'Coffee',
                'displayOrder': 1,
              },
            ],
          });
        }),
      );

      final categories = await repo.listCategories();
      expect(categories.length, 1);
      expect(categories.first.name, 'Coffee');
    });

    test('RemoteCatalogRepository fetches paginated catalog and detail', () async {
      final repo = RemoteCatalogRepository(
        apiClient: await _makeApiClient((options) async {
          if (options.uri.path.endsWith('/catalog')) {
            expect(options.uri.queryParameters['categoryId'], 'cat-1');
            expect(options.uri.queryParameters['search'], 'latte');
            return _jsonBody(200, {
              'success': true,
              'data': {
                'items': <Object?>[],
                'pagination': {
                  'page': 0,
                  'size': 20,
                  'totalElements': 0,
                  'totalPages': 0,
                  'first': true,
                  'last': true,
                },
              },
            });
          }
          return _jsonBody(404, {
            'success': false,
            'error': {'code': 'PRODUCT_NOT_FOUND', 'message': 'Not found'},
          });
        }),
      );

      final page = await repo.listCatalog(
        storeId: 'store-1',
        search: 'latte',
        categoryId: 'cat-1',
      );
      expect(page.items, isEmpty);

      await expectLater(
        () => repo.getProductDetail(storeId: 'store-1', productId: 'missing'),
        throwsA(
          isA<AuthFailure>()
              .having((f) => f.statusCode, 'statusCode', 404)
              .having((f) => f.code, 'code', 'PRODUCT_NOT_FOUND'),
        ),
      );
    });

    test('RemoteStoreRepository maps 401, 403, 500, and timeout', () async {
      for (final status in [401, 403, 500]) {
        final repo = RemoteStoreRepository(
          apiClient: await _makeApiClient((options) async {
            return _jsonBody(status, '');
          }),
        );
        await expectLater(
          () => repo.listStores(),
          throwsA(
            isA<AuthFailure>().having((f) => f.statusCode, 'statusCode', status),
          ),
        );
      }

      final timeoutRepo = RemoteStoreRepository(
        apiClient: await _makeApiClient((options) async {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.receiveTimeout,
          );
        }),
      );
      await expectLater(
        () => timeoutRepo.listStores(),
        throwsA(
          isA<AuthFailure>()
              .having((f) => f.code, 'code', 'NETWORK_TIMEOUT')
              .having((f) => f.isTransient, 'isTransient', isTrue),
        ),
      );
    });
  });
}
