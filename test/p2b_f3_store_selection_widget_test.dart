import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_coffee_mobile/app/app.dart';
import 'package:smart_coffee_mobile/app/config/app_environment.dart';
import 'package:smart_coffee_mobile/app/router/app_router.dart';
import 'package:smart_coffee_mobile/core/localization/generated/app_localizations.dart';
import 'package:smart_coffee_mobile/features/home/presentation/home_screen.dart';
import 'package:smart_coffee_mobile/features/menu/presentation/menu_screen.dart';
import 'package:smart_coffee_mobile/features/store/application/selected_store_context.dart';
import 'package:smart_coffee_mobile/features/store/domain/store_models.dart';
import 'package:smart_coffee_mobile/features/store/presentation/store_location_screen.dart';

import 'support/p2b_f3_fakes.dart';

AppEnvironmentResult _env() => AppEnvironment.validate(
  apiBaseUrl: 'https://api.example.test',
  environmentName: 'test',
  releaseMode: true,
);

FakeCatalogRepository _catalog() => FakeCatalogRepository(
  productsByStore: {
    bkk02Store.storeId: const [],
    bkk1Store.storeId: const [latteProduct],
  },
);

Future<GoRouter> _pumpApp(
  WidgetTester tester, {
  required SelectedStoreContext storeContext,
  required FakeStoreRepository storeRepository,
  required FakeCatalogRepository catalogRepository,
  String initialLocation = '/home',
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = createAppRouter(
    environment: _env(),
    diagnosticsEnabled: false,
    storeContext: storeContext,
    storeRepository: storeRepository,
    categoryRepository: FakeCategoryRepository(),
    catalogRepository: catalogRepository,
  );
  addTearDown(router.dispose);
  router.go(initialLocation);
  await tester.pumpWidget(SmartCoffeeApp(router: router));
  await tester.pumpAndSettle();
  return router;
}

Widget _wrap(
  Widget child, {
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, widget) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: widget!,
      );
    },
    home: child,
  );
}

void _setView(WidgetTester tester, {Size size = const Size(320, 640)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets(
    'S01-S04 Home does not auto-select and selects through Store Location',
    (tester) async {
      final storeContext = SelectedStoreContext();
      final storeRepository = FakeStoreRepository(
        stores: [bkk02Store, bkk1Store],
      );
      final catalogRepository = _catalog();

      await _pumpApp(
        tester,
        storeContext: storeContext,
        storeRepository: storeRepository,
        catalogRepository: catalogRepository,
      );

      expect(find.byKey(const ValueKey('home-no-store')), findsOneWidget);
      expect(find.text('No Store Selected'), findsOneWidget);
      expect(find.text('Select a store to browse products.'), findsOneWidget);
      expect(find.byKey(const ValueKey('home-select-store')), findsOneWidget);
      expect(storeContext.hasSelectedStore, isFalse);
      expect(storeRepository.getStoreCalls, isEmpty);
      expect(catalogRepository.requestedStoreIds, isEmpty);

      await tester.tap(find.byKey(const ValueKey('home-select-store')));
      await tester.pumpAndSettle();
      expect(find.byType(StoreLocationScreen), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('store-option-store-bkk02')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('home-selected-store-bar')),
        findsOneWidget,
      );
      expect(find.text('BKK02 Toul Kork'), findsOneWidget);
      expect(find.text('No products available at this store.'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('home-empty-change-store')),
        findsOneWidget,
      );
      expect(storeContext.selectedStoreId, bkk02Store.storeId);
    },
  );

  testWidgets('S09-S10 Home Change Store switches to a stocked store', (
    tester,
  ) async {
    final storeContext = SelectedStoreContext()..selectStore(bkk02Store);
    final storeRepository = FakeStoreRepository(
      stores: [bkk02Store, bkk1Store],
    );
    final catalogRepository = _catalog();

    await _pumpApp(
      tester,
      storeContext: storeContext,
      storeRepository: storeRepository,
      catalogRepository: catalogRepository,
    );

    expect(find.text('No products available at this store.'), findsOneWidget);

    final changeStore = find.byKey(const ValueKey('home-empty-change-store'));
    await tester.ensureVisible(changeStore);
    await tester.pumpAndSettle();
    await tester.tap(changeStore);
    await tester.pumpAndSettle();
    expect(find.byType(StoreLocationScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('store-option-store-bkk1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
    expect(find.text('BKK1 Central'), findsOneWidget);
    expect(find.text('Iced Latte'), findsOneWidget);
    expect(find.text('No products available at this store.'), findsNothing);
    expect(storeContext.selectedStoreId, bkk1Store.storeId);
  });

  testWidgets(
    'S05-S08 Menu selects and changes stores without auto-selection',
    (tester) async {
      final storeContext = SelectedStoreContext();
      final storeRepository = FakeStoreRepository(
        stores: [bkk02Store, bkk1Store],
      );
      final catalogRepository = _catalog();

      await _pumpApp(
        tester,
        storeContext: storeContext,
        storeRepository: storeRepository,
        catalogRepository: catalogRepository,
        initialLocation: '/menu',
      );

      expect(find.byType(MenuScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('menu-no-store')), findsOneWidget);
      expect(find.text('No Store Selected'), findsOneWidget);
      expect(find.text('Select a store to browse products.'), findsOneWidget);
      expect(find.byKey(const ValueKey('menu-select-store')), findsOneWidget);
      expect(storeContext.hasSelectedStore, isFalse);
      expect(catalogRepository.requestedStoreIds, isEmpty);

      await tester.tap(find.byKey(const ValueKey('menu-select-store')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('store-option-store-bkk1')));
      await tester.pumpAndSettle();

      expect(find.byType(MenuScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('menu-selected-store-bar')),
        findsOneWidget,
      );
      expect(find.text('BKK1 Central'), findsOneWidget);
      expect(find.text('Iced Latte'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('menu-change-store')));
      await tester.pumpAndSettle();
      expect(find.byType(StoreLocationScreen), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('store-option-store-bkk02')));
      await tester.pumpAndSettle();

      expect(find.byType(MenuScreen), findsOneWidget);
      expect(find.text('BKK02 Toul Kork'), findsOneWidget);
      expect(find.text('No products available at this store.'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('menu-empty-change-store')),
        findsOneWidget,
      );
      expect(find.text('Iced Latte'), findsNothing);
    },
  );

  testWidgets('S11-S12 root Store Location selection safely lands on Home', (
    tester,
  ) async {
    final storeContext = SelectedStoreContext();
    final storeRepository = FakeStoreRepository(stores: [bkk1Store]);
    final catalogRepository = _catalog();

    final router = await _pumpApp(
      tester,
      storeContext: storeContext,
      storeRepository: storeRepository,
      catalogRepository: catalogRepository,
      initialLocation: '/store-location',
    );

    expect(find.byType(StoreLocationScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('store-option-store-bkk1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/home');
    expect(storeContext.selectedStoreId, bkk1Store.storeId);
    expect(find.text('BKK1 Central'), findsOneWidget);
  });

  testWidgets('S12 root Store Location back safely returns Home', (
    tester,
  ) async {
    final storeContext = SelectedStoreContext();
    final storeRepository = FakeStoreRepository(stores: [bkk1Store]);

    await _pumpApp(
      tester,
      storeContext: storeContext,
      storeRepository: storeRepository,
      catalogRepository: _catalog(),
      initialLocation: '/store-location',
    );

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
  });

  testWidgets('S16 valid persisted store restores on a fresh app start', (
    tester,
  ) async {
    final storage = FakeSelectedStoreStorage(value: bkk1Store.storeId);
    final storeContext = SelectedStoreContext(storage: storage);
    final storeRepository = FakeStoreRepository(
      stores: [bkk02Store, bkk1Store],
    );

    await _pumpApp(
      tester,
      storeContext: storeContext,
      storeRepository: storeRepository,
      catalogRepository: _catalog(),
    );

    expect(
      find.byKey(const ValueKey('home-selected-store-bar')),
      findsOneWidget,
    );
    expect(find.text('BKK1 Central'), findsOneWidget);
    expect(find.text('Iced Latte'), findsOneWidget);
    expect(storage.value, bkk1Store.storeId);
    expect(storeRepository.getStoreCalls, [bkk1Store.storeId]);
  });

  testWidgets('S17 inactive persisted store is rejected on app start', (
    tester,
  ) async {
    final storage = FakeSelectedStoreStorage(value: inactiveStore.storeId);
    final storeContext = SelectedStoreContext(storage: storage);
    final storeRepository = FakeStoreRepository(
      stores: [bkk02Store, bkk1Store, inactiveStore],
    );

    await _pumpApp(
      tester,
      storeContext: storeContext,
      storeRepository: storeRepository,
      catalogRepository: _catalog(),
    );

    expect(find.byKey(const ValueKey('home-no-store')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-selected-store-bar')), findsNothing);
    expect(storeContext.hasSelectedStore, isFalse);
    expect(storage.value, isNull);
  });

  testWidgets('S18 deleted persisted store is rejected on app start', (
    tester,
  ) async {
    final storage = FakeSelectedStoreStorage(value: 'store-deleted');
    final storeContext = SelectedStoreContext(storage: storage);
    final storeRepository = FakeStoreRepository(
      stores: [bkk02Store, bkk1Store],
    );

    await _pumpApp(
      tester,
      storeContext: storeContext,
      storeRepository: storeRepository,
      catalogRepository: _catalog(),
    );

    expect(find.byKey(const ValueKey('home-no-store')), findsOneWidget);
    expect(storeContext.hasSelectedStore, isFalse);
    expect(storage.value, isNull);
  });

  testWidgets('inactive store option cannot be selected', (tester) async {
    final storeContext = SelectedStoreContext();
    final storeRepository = FakeStoreRepository(
      stores: [bkk1Store, inactiveStore],
    );

    await _pumpApp(
      tester,
      storeContext: storeContext,
      storeRepository: storeRepository,
      catalogRepository: _catalog(),
      initialLocation: '/store-location',
    );

    final inactiveTile = tester.widget<ListTile>(
      find.byKey(const ValueKey('store-option-store-inactive')),
    );
    expect(inactiveTile.enabled, isFalse);
    await tester.tap(
      find.byKey(const ValueKey('store-option-store-inactive')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(find.byType(StoreLocationScreen), findsOneWidget);
    expect(storeContext.hasSelectedStore, isFalse);
  });

  testWidgets('S20-S21 Khmer no-store Home is safe at 320px and 2x text', (
    tester,
  ) async {
    _setView(tester);
    final storeContext = SelectedStoreContext();
    await tester.pumpWidget(
      _wrap(
        HomeScreen(
          storeContext: storeContext,
          storeRepository: FakeStoreRepository(stores: [bkk02Store]),
          catalogRepository: _catalog(),
        ),
        locale: const Locale('km'),
        textScaler: const TextScaler.linear(2),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('មិនបានជ្រើសរើសហាងទេ'), findsOneWidget);
    expect(find.text('សូមជ្រើសរើសហាងដើម្បីមើលមុខទំនិញ។'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'selected store bar stays usable with long text at 320px and 2x',
    (tester) async {
      _setView(tester);
      const longStore = StoreResponse(
        storeId: 'store-long',
        storeCode: 'LONG',
        storeName: 'SMART Coffee Bakery Phnom Penh Toul Kork Branch',
        open: true,
        active: true,
      );
      final storeContext = SelectedStoreContext()..selectStore(longStore);
      await tester.pumpWidget(
        _wrap(
          HomeScreen(
            storeContext: storeContext,
            storeRepository: FakeStoreRepository(stores: [longStore]),
            catalogRepository: FakeCatalogRepository(
              productsByStore: {
                longStore.storeId: const [latteProduct],
              },
            ),
          ),
          locale: const Locale('km'),
          textScaler: const TextScaler.linear(2),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('home-selected-store-bar')),
        findsOneWidget,
      );
      expect(find.text('ប្តូរហាង'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Khmer Menu and Store Location remain usable at 320px and 2x', (
    tester,
  ) async {
    _setView(tester);
    final storeContext = SelectedStoreContext()..selectStore(bkk1Store);
    await tester.pumpWidget(
      _wrap(
        MenuScreen(
          storeContext: storeContext,
          storeRepository: FakeStoreRepository(stores: [bkk1Store]),
          categoryRepository: FakeCategoryRepository(),
          catalogRepository: _catalog(),
        ),
        locale: const Locale('km'),
        textScaler: const TextScaler.linear(2),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('menu-selected-store-bar')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _wrap(
        StoreLocationScreen(
          storeContext: storeContext,
          storeRepository: FakeStoreRepository(stores: [bkk02Store, bkk1Store]),
        ),
        locale: const Locale('km'),
        textScaler: const TextScaler.linear(2),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(StoreLocationScreen), findsOneWidget);
    expect(find.text('BKK1 Central'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
