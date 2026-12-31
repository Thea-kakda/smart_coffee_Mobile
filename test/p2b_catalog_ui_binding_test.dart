import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/core/api/paginated_response.dart';
import 'package:smart_coffee_mobile/core/localization/generated/app_localizations.dart';
import 'package:smart_coffee_mobile/core/widgets/product_image.dart';
import 'package:smart_coffee_mobile/features/home/presentation/home_screen.dart';
import 'package:smart_coffee_mobile/features/menu/domain/catalog_models.dart';
import 'package:smart_coffee_mobile/features/menu/domain/catalog_repository.dart';
import 'package:smart_coffee_mobile/features/menu/presentation/menu_screen.dart';
import 'package:smart_coffee_mobile/features/product/presentation/product_detail_screen.dart';
import 'package:smart_coffee_mobile/features/store/application/selected_store_context.dart';
import 'package:smart_coffee_mobile/features/store/domain/store_models.dart';
import 'package:smart_coffee_mobile/features/store/domain/store_repository.dart';

const _store1 = StoreResponse(
  storeId: 'store-1',
  storeCode: 'PP-01',
  storeName: 'Phnom Penh Central',
  address: 'St 123',
  phone: '+855 12 345 678',
  open: true,
  active: true,
);

const _store2 = StoreResponse(
  storeId: 'store-2',
  storeCode: 'SR-01',
  storeName: 'Siem Reap Old Market',
  open: true,
  active: true,
);

const _cat1 = CategoryResponse(
  categoryId: 'cat-1',
  code: 'COFFEE',
  name: 'Coffee',
  displayOrder: 1,
);

const _prod1 = ProductSummaryResponse(
  productId: 'prod-1',
  productCode: 'LATTE-01',
  categoryId: 'cat-1',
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

class _FakeStoreRepository implements StoreRepository {
  _FakeStoreRepository({this.stores = const [_store1]});
  final List<StoreResponse> stores;

  @override
  Future<StoreResponse> getStore(String storeId) async =>
      stores.firstWhere((s) => s.storeId == storeId);

  @override
  Future<PaginatedResponse<StoreResponse>> listStores({
    String search = '',
    int page = 0,
    int size = 20,
  }) async {
    return PaginatedResponse<StoreResponse>(
      items: stores,
      pagination: PaginationMeta(
        page: 0,
        size: size,
        totalElements: stores.length,
        totalPages: 1,
        first: true,
        last: true,
      ),
    );
  }
}

class _FakeCategoryRepository implements CategoryRepository {
  @override
  Future<List<CategoryResponse>> listCategories() async => const [_cat1];
}

class _FakeCatalogRepository implements CatalogRepository {
  _FakeCatalogRepository({this.onListCatalog});

  final Future<PaginatedResponse<ProductSummaryResponse>> Function(
    String storeId,
    String search,
    String? categoryId,
    int page,
  )?
  onListCatalog;

  @override
  Future<PaginatedResponse<ProductSummaryResponse>> listCatalog({
    required String storeId,
    String search = '',
    String? categoryId,
    bool availableOnly = false,
    int page = 0,
    int size = 20,
  }) async {
    if (onListCatalog != null) {
      return onListCatalog!(storeId, search, categoryId, page);
    }
    return const PaginatedResponse<ProductSummaryResponse>(
      items: [_prod1],
      pagination: PaginationMeta(
        page: 0,
        size: 20,
        totalElements: 1,
        totalPages: 1,
        first: true,
        last: true,
      ),
    );
  }

  @override
  Future<ProductDetailsResponse> getProductDetail({
    required String storeId,
    required String productId,
  }) async {
    return const ProductDetailsResponse(
      productId: 'prod-1',
      productCode: 'LATTE-01',
      categoryId: 'cat-1',
      categoryName: 'Coffee',
      name: 'Iced Latte',
      description: 'Double shot espresso with cold milk',
      imageUrl: null,
      price: 3.5,
      currencyCode: 'USD',
      available: true,
      preparationMinutes: 4,
      visible: true,
      orderable: true,
      inStock: true,
      variants: [
        CatalogVariantResponse(
          variantId: 'var-1',
          code: 'LARGE',
          name: 'Large',
          price: 4.25,
          currencyCode: 'USD',
          active: true,
          orderable: true,
          inStock: true,
        ),
      ],
      customizationGroups: [
        CustomizationGroupResponse(
          groupId: 'grp-1',
          code: 'SUGAR',
          name: 'Sugar Level',
          selectionType: 'SINGLE',
          required: true,
          minimumSelections: 1,
          maximumSelections: 1,
          defaultOptionId: 'opt-1',
          options: [
            CustomizationOptionResponse(
              optionId: 'opt-1',
              code: '50',
              name: '50% Sugar',
              additionalPrice: 0,
              available: true,
              isDefault: true,
            ),
          ],
        ),
      ],
    );
  }
}

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  testWidgets('HomeScreen binds real products, handles error & retry', (
    tester,
  ) async {
    var shouldFail = true;
    final storeCtx = SelectedStoreContext()..selectStore(_store1);
    final catalogRepo = _FakeCatalogRepository(
      onListCatalog: (storeId, search, categoryId, page) async {
        if (shouldFail) {
          throw Exception('Network error');
        }
        return const PaginatedResponse<ProductSummaryResponse>(
          items: [_prod1],
          pagination: PaginationMeta(
            page: 0,
            size: 6,
            totalElements: 1,
            totalPages: 1,
            first: true,
            last: true,
          ),
        );
      },
    );

    await tester.pumpWidget(
      _wrap(
        HomeScreen(
          storeContext: storeCtx,
          storeRepository: _FakeStoreRepository(),
          catalogRepository: catalogRepo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load catalog right now.'), findsOneWidget);
    shouldFail = false;
    await tester.ensureVisible(find.text('Retry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Iced Latte'), findsOneWidget);
    expect(find.text('USD 3.50'), findsOneWidget);
  });

  testWidgets('HomeScreen prevents stale response on store switch', (
    tester,
  ) async {
    final storeCtx = SelectedStoreContext()..selectStore(_store1);
    final completer1 = Completer<PaginatedResponse<ProductSummaryResponse>>();
    final catalogRepo = _FakeCatalogRepository(
      onListCatalog: (storeId, search, categoryId, page) {
        if (storeId == 'store-1') {
          return completer1.future;
        }
        return Future.value(
          const PaginatedResponse<ProductSummaryResponse>(
            items: [
              ProductSummaryResponse(
                productId: 'prod-2',
                productCode: 'MATCHA-01',
                categoryId: 'cat-1',
                categoryName: 'Tea',
                name: 'Iced Matcha',
                price: 4.0,
                currencyCode: 'USD',
                available: true,
                preparationMinutes: 3,
                customizable: false,
                visible: true,
                orderable: true,
                inStock: true,
              ),
            ],
            pagination: PaginationMeta(
              page: 0,
              size: 6,
              totalElements: 1,
              totalPages: 1,
              first: true,
              last: true,
            ),
          ),
        );
      },
    );

    await tester.pumpWidget(
      _wrap(
        HomeScreen(
          storeContext: storeCtx,
          storeRepository: _FakeStoreRepository(stores: [_store1, _store2]),
          catalogRepository: catalogRepo,
        ),
      ),
    );
    await tester.pump();

    storeCtx.selectStore(_store2);
    await tester.pumpAndSettle();
    expect(find.text('Iced Matcha'), findsOneWidget);

    // Complete stale store-1 response; UI must NOT revert to Iced Latte.
    completer1.complete(
      const PaginatedResponse<ProductSummaryResponse>(
        items: [_prod1],
        pagination: PaginationMeta(
          page: 0,
          size: 6,
          totalElements: 1,
          totalPages: 1,
          first: true,
          last: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Iced Matcha'), findsOneWidget);
    expect(find.text('Iced Latte'), findsNothing);
  });

  testWidgets('MenuScreen supports categories, search, and pagination', (
    tester,
  ) async {
    final storeCtx = SelectedStoreContext()..selectStore(_store1);
    final catalogRepo = _FakeCatalogRepository(
      onListCatalog: (storeId, search, categoryId, page) async {
        if (search == 'none') {
          return const PaginatedResponse<ProductSummaryResponse>(
            items: [],
            pagination: PaginationMeta(
              page: 0,
              size: 20,
              totalElements: 0,
              totalPages: 0,
              first: true,
              last: true,
            ),
          );
        }
        return PaginatedResponse<ProductSummaryResponse>(
          items: [_prod1],
          pagination: PaginationMeta(
            page: page,
            size: 20,
            totalElements: 2,
            totalPages: 2,
            first: page == 0,
            last: page == 1,
          ),
        );
      },
    );

    await tester.pumpWidget(
      _wrap(
        MenuScreen(
          storeContext: storeCtx,
          storeRepository: _FakeStoreRepository(),
          categoryRepository: _FakeCategoryRepository(),
          catalogRepository: catalogRepo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Coffee'), findsWidgets);
    expect(find.text('Iced Latte'), findsOneWidget);
    expect(find.text('Load more'), findsOneWidget);

    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(find.text('Load more'), findsNothing);
  });

  testWidgets(
    'ProductDetailScreen displays variants, customizations, and disabled Add to Cart',
    (tester) async {
      final storeCtx = SelectedStoreContext()..selectStore(_store1);
      await tester.pumpWidget(
        _wrap(
          ProductDetailScreen(
            productId: 'prod-1',
            storeContext: storeCtx,
            catalogRepository: _FakeCatalogRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Iced Latte'), findsWidgets);
      expect(find.text('Large (USD 4.25)'), findsOneWidget);
      expect(find.text('Sugar Level'), findsOneWidget);
      expect(find.text('50% Sugar'), findsOneWidget);
      expect(
        find.text('Cart integration is not available yet.'),
        findsOneWidget,
      );
      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNull);
    },
  );

  testWidgets('ProductImage renders placeholder for missing/invalid URL', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const Scaffold(
          body: ProductImage(imageUrl: 'not-a-valid-url', width: 80, height: 80),
        ),
      ),
    );
    expect(find.byIcon(Icons.local_cafe_outlined), findsOneWidget);
  });

  testWidgets('HomeScreen renders in Khmer at 320px width without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final storeCtx = SelectedStoreContext()..selectStore(_store1);
    await tester.pumpWidget(
      _wrap(
        HomeScreen(
          storeContext: storeCtx,
          storeRepository: _FakeStoreRepository(),
          catalogRepository: _FakeCatalogRepository(),
        ),
        locale: const Locale('km'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Iced Latte'), findsOneWidget);
  });
}
