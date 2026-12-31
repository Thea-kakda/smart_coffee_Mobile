import 'dart:async';

import 'package:smart_coffee_mobile/core/api/paginated_response.dart';
import 'package:smart_coffee_mobile/features/menu/domain/catalog_models.dart';
import 'package:smart_coffee_mobile/features/menu/domain/catalog_repository.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_failure.dart';
import 'package:smart_coffee_mobile/features/store/application/selected_store_storage.dart';
import 'package:smart_coffee_mobile/features/store/domain/store_models.dart';
import 'package:smart_coffee_mobile/features/store/domain/store_repository.dart';

const bkk02Store = StoreResponse(
  storeId: 'store-bkk02',
  storeCode: 'BKK02',
  storeName: 'BKK02 Toul Kork',
  address: 'Street 315',
  phone: '+855 12 000 002',
  open: true,
  active: true,
);

const bkk1Store = StoreResponse(
  storeId: 'store-bkk1',
  storeCode: 'BKK1',
  storeName: 'BKK1 Central',
  address: 'Street 51',
  phone: '+855 12 000 001',
  open: true,
  active: true,
);

const inactiveStore = StoreResponse(
  storeId: 'store-inactive',
  storeCode: 'OLD',
  storeName: 'Old Branch',
  open: false,
  active: false,
);

const latteProduct = ProductSummaryResponse(
  productId: 'prod-latte',
  productCode: 'LATTE-01',
  categoryId: 'cat-coffee',
  categoryName: 'Coffee',
  name: 'Iced Latte',
  description: 'Espresso with milk',
  imageUrl: null,
  price: 3.5,
  currencyCode: 'USD',
  available: true,
  preparationMinutes: 4,
  customizable: true,
  visible: true,
  orderable: true,
  inStock: true,
);

const matchaProduct = ProductSummaryResponse(
  productId: 'prod-matcha',
  productCode: 'MATCHA-01',
  categoryId: 'cat-tea',
  categoryName: 'Tea',
  name: 'Iced Matcha',
  description: 'Green tea latte',
  imageUrl: null,
  price: 4.0,
  currencyCode: 'USD',
  available: true,
  preparationMinutes: 3,
  customizable: false,
  visible: true,
  orderable: true,
  inStock: true,
);

PaginatedResponse<ProductSummaryResponse> productPage(
  List<ProductSummaryResponse> items, {
  int page = 0,
  int size = 20,
  int? totalElements,
}) {
  final total = totalElements ?? items.length;
  final totalPages = total == 0 ? 0 : (total / size).ceil();
  return PaginatedResponse<ProductSummaryResponse>(
    items: items,
    pagination: PaginationMeta(
      page: page,
      size: size,
      totalElements: total,
      totalPages: totalPages,
      first: page == 0,
      last: page + 1 >= totalPages,
    ),
  );
}

final class FakeStoreRepository implements StoreRepository {
  FakeStoreRepository({
    required this.stores,
    Map<String, AuthFailure>? getStoreFailures,
  }) : getStoreFailures = getStoreFailures ?? const {};

  final List<StoreResponse> stores;
  final Map<String, AuthFailure> getStoreFailures;
  final Map<String, Completer<void>> getStoreGates = {};
  final List<String> getStoreCalls = [];

  @override
  Future<PaginatedResponse<StoreResponse>> listStores({
    String search = '',
    int page = 0,
    int size = 20,
  }) async {
    final filtered =
        search.isEmpty
            ? stores
            : stores
                .where(
                  (store) => store.storeName.toLowerCase().contains(
                    search.toLowerCase(),
                  ),
                )
                .toList(growable: false);
    return PaginatedResponse<StoreResponse>(
      items: filtered,
      pagination: PaginationMeta(
        page: page,
        size: size,
        totalElements: filtered.length,
        totalPages: filtered.isEmpty ? 0 : 1,
        first: true,
        last: true,
      ),
    );
  }

  @override
  Future<StoreResponse> getStore(String storeId) async {
    getStoreCalls.add(storeId);
    final gate = getStoreGates[storeId];
    if (gate != null) await gate.future;
    final failure = getStoreFailures[storeId];
    if (failure != null) throw failure;
    return stores.firstWhere(
      (store) => store.storeId == storeId,
      orElse:
          () =>
              throw const AuthFailure(code: 'STORE_NOT_FOUND', statusCode: 404),
    );
  }
}

final class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({
    required this.productsByStore,
    Map<String, Completer<void>>? gates,
  }) : gates = gates ?? const {};

  final Map<String, List<ProductSummaryResponse>> productsByStore;
  final Map<String, Completer<void>> gates;
  final List<String> requestedStoreIds = [];

  @override
  Future<PaginatedResponse<ProductSummaryResponse>> listCatalog({
    required String storeId,
    String search = '',
    String? categoryId,
    bool availableOnly = false,
    int page = 0,
    int size = 20,
  }) async {
    requestedStoreIds.add(storeId);
    final gate = gates[storeId];
    if (gate != null) await gate.future;
    final items = productsByStore[storeId] ?? const [];
    return productPage(items, page: page, size: size);
  }

  @override
  Future<ProductDetailsResponse> getProductDetail({
    required String storeId,
    required String productId,
  }) {
    throw UnimplementedError();
  }
}

final class FakeCategoryRepository implements CategoryRepository {
  @override
  Future<List<CategoryResponse>> listCategories() async => const [];
}

final class FakeSelectedStoreStorage implements SelectedStoreStorage {
  FakeSelectedStoreStorage({this.value, this.failRead = false});

  String? value;
  bool failRead;
  int writes = 0;
  int clears = 0;

  @override
  Future<String?> readSelectedStoreId() async {
    if (failRead) throw StateError('storage unavailable');
    return value;
  }

  @override
  Future<void> writeSelectedStoreId(String storeId) async {
    writes += 1;
    value = storeId;
  }

  @override
  Future<void> clearSelectedStoreId() async {
    clears += 1;
    value = null;
  }
}
