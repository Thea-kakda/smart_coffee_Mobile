import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';
import '../../../core/widgets/product_image.dart';
import '../../store/application/selected_store_context.dart';
import '../../store/domain/store_repository.dart';
import '../../store/presentation/selected_store_bar.dart';
import '../domain/catalog_models.dart';
import '../domain/catalog_repository.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    this.storeContext,
    this.storeRepository,
    this.categoryRepository,
    this.catalogRepository,
  });

  final SelectedStoreContext? storeContext;
  final StoreRepository? storeRepository;
  final CategoryRepository? categoryRepository;
  final CatalogRepository? catalogRepository;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  int _selected = 0;
  final _searchController = TextEditingController();
  List<CategoryResponse> _categories = const [];
  String? _selectedCategoryId;
  List<ProductSummaryResponse> _products = const [];
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasError = false;
  int _currentPage = 0;
  bool _isLastPage = true;
  int _lastLoadedEpoch = -1;
  bool _restoringStore = false;

  bool get _isLive => widget.catalogRepository != null;

  @override
  void initState() {
    super.initState();
    widget.storeContext?.addListener(_onStoreChanged);
    if (_isLive) {
      _loadInitial();
    }
  }

  @override
  void dispose() {
    widget.storeContext?.removeListener(_onStoreChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (!_isLive || _restoringStore) return;
    final epoch = widget.storeContext?.selectionEpoch ?? 0;
    if (epoch != _lastLoadedEpoch) {
      _loadCatalog(reset: true);
    }
  }

  Future<void> _loadInitial() async {
    if (widget.categoryRepository != null) {
      try {
        final cats = await widget.categoryRepository!.listCategories();
        if (mounted) {
          setState(() => _categories = cats);
        }
      } catch (_) {
        // Categories failure should not block catalog retry.
      }
    }
    await _loadCatalog(reset: true);
  }

  Future<void> _loadCatalog({required bool reset}) async {
    final catalogRepo = widget.catalogRepository;
    if (catalogRepo == null) return;
    final storeCtx = widget.storeContext;

    if (reset) {
      setState(() {
        _loading = true;
        _hasError = false;
        _currentPage = 0;
      });
    } else {
      setState(() {
        _loadingMore = true;
        _hasError = false;
      });
    }

    try {
      if (storeCtx != null &&
          !storeCtx.hasSelectedStore &&
          widget.storeRepository != null) {
        _restoringStore = true;
        try {
          await storeCtx.restoreSelectedStore(widget.storeRepository!);
        } finally {
          _restoringStore = false;
        }
        if (!mounted) return;
      }

      final storeId = storeCtx?.selectedStoreId;
      if (storeId == null || storeId.isEmpty) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _loadingMore = false;
          _products = const [];
          _isLastPage = true;
        });
        return;
      }

      final epoch = storeCtx?.selectionEpoch ?? 0;
      _lastLoadedEpoch = epoch;
      final nextPage = reset ? 0 : _currentPage + 1;
      final page = await catalogRepo.listCatalog(
        storeId: storeId,
        search: _searchController.text.trim(),
        categoryId: _selectedCategoryId,
        page: nextPage,
        size: 20,
      );
      if (!mounted) return;
      if ((storeCtx?.selectionEpoch ?? 0) != epoch) return;

      setState(() {
        _loading = false;
        _loadingMore = false;
        _currentPage = page.pagination.page;
        _isLastPage = page.pagination.last;
        _products = reset ? page.items : [..._products, ...page.items];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
        _hasError = true;
      });
    }
  }

  void _openStoreLocation() {
    context.push('/store-location');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_isLive) {
      return _buildLiveMenu(context, l10n);
    }
    final categories = [
      l10n.menuCategoryAll,
      l10n.menuCategoryCoffee,
      l10n.menuCategoryBakery,
      l10n.menuCategoryTea,
      l10n.menuCategorySeasonal,
    ];
    final items = [
      (
        l10n.homeProductIcedCoffee,
        Icons.local_cafe_outlined,
        '/product/iced-coffee',
      ),
      (
        l10n.homeProductCroissant,
        Icons.bakery_dining_outlined,
        '/product/croissant',
      ),
      (
        l10n.menuCategoryTea,
        Icons.emoji_food_beverage_outlined,
        '/product/tea',
      ),
      (
        l10n.menuCategorySeasonal,
        Icons.auto_awesome_outlined,
        '/product/seasonal',
      ),
    ];
    return CustomerScaffoldScreen(
      title: l10n.menuTitle,
      subtitle: l10n.menuSubtitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < categories.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      key: ValueKey('menu-cat-$i'),
                      label: Text(categories[i]),
                      selected: _selected == i,
                      onSelected: (_) => setState(() => _selected = i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: SmartCoffeeTokens.spacing16),
          LayoutBuilder(
            builder: (context, c) {
              final width =
                  c.maxWidth > 520 ? (c.maxWidth - 12) / 2 : c.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final item in items)
                    SizedBox(
                      width: width,
                      child: _MenuItemCard(
                        name: item.$1,
                        icon: item.$2,
                        onTap: () => context.push(item.$3),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: SmartCoffeeTokens.spacing16),
          PreviewNotice(message: l10n.previewDataNotice),
        ],
      ),
    );
  }

  Widget _buildLiveMenu(BuildContext context, AppLocalizations l10n) {
    final hasStore = widget.storeContext?.hasSelectedStore ?? false;
    return CustomerScaffoldScreen(
      title: l10n.menuTitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _loadCatalog(reset: true),
            decoration: InputDecoration(
              hintText: l10n.menuTitle,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: () => _loadCatalog(reset: true),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
              ),
              isDense: true,
            ),
          ),
          const SizedBox(height: SmartCoffeeTokens.spacing12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(l10n.menuCategoryAll),
                    selected: _selectedCategoryId == null,
                    onSelected: (_) {
                      setState(() => _selectedCategoryId = null);
                      _loadCatalog(reset: true);
                    },
                  ),
                ),
                for (final category in _categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category.name),
                      selected: _selectedCategoryId == category.categoryId,
                      onSelected: (_) {
                        setState(
                          () => _selectedCategoryId = category.categoryId,
                        );
                        _loadCatalog(reset: true);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: SmartCoffeeTokens.spacing16),
          if (hasStore) ...[
            SelectedStoreBar(
              key: const ValueKey('menu-selected-store-bar'),
              storeName: widget.storeContext!.selectedStore!.storeName,
              changeStoreButtonKey: const ValueKey('menu-change-store'),
              onChangeStore: _openStoreLocation,
            ),
            const SizedBox(height: SmartCoffeeTokens.spacing16),
          ],
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_hasError)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
                child: Column(
                  children: [
                    Text(l10n.catalogLoadError),
                    const SizedBox(height: SmartCoffeeTokens.spacing8),
                    OutlinedButton(
                      onPressed: () => _loadCatalog(reset: true),
                      child: Text(l10n.catalogRetry),
                    ),
                  ],
                ),
              ),
            )
          else if (!hasStore)
            Card(
              key: const ValueKey('menu-no-store'),
              child: Padding(
                padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
                child: Column(
                  children: [
                    Text(
                      l10n.noStoreSelected,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: SmartCoffeeTokens.spacing8),
                    Text(
                      l10n.catalogSelectStorePrompt,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: SmartCoffeeTokens.spacing12),
                    OutlinedButton(
                      key: const ValueKey('menu-select-store'),
                      onPressed: _openStoreLocation,
                      child: Text(l10n.storeSelectAction),
                    ),
                  ],
                ),
              ),
            )
          else if (_products.isEmpty)
            Card(
              key: const ValueKey('menu-empty-store'),
              child: Padding(
                padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
                child: Column(
                  children: [
                    Text(l10n.catalogEmpty, textAlign: TextAlign.center),
                    const SizedBox(height: SmartCoffeeTokens.spacing12),
                    OutlinedButton(
                      key: const ValueKey('menu-empty-change-store'),
                      onPressed: _openStoreLocation,
                      child: Text(l10n.storeChangeAction),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            for (final product in _products)
              Card(
                margin: const EdgeInsets.only(
                  bottom: SmartCoffeeTokens.spacing12,
                ),
                child: ListTile(
                  leading: ProductImage(
                    imageUrl: product.imageUrl,
                    width: 52,
                    height: 52,
                  ),
                  title: Text(product.name),
                  subtitle: Text(
                    '${product.categoryName} • ${product.currencyCode} ${product.price.toStringAsFixed(2)}'
                    '${product.orderable ? '' : ' • ${l10n.catalogUnavailable}'}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/product/${product.productId}'),
                ),
              ),
            if (!_isLastPage)
              Padding(
                padding: const EdgeInsets.only(top: SmartCoffeeTokens.spacing8),
                child: OutlinedButton(
                  onPressed:
                      _loadingMore ? null : () => _loadCatalog(reset: false),
                  child:
                      _loadingMore
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : Text(l10n.catalogLoadMore),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  const _MenuItemCard({
    required this.name,
    required this.icon,
    required this.onTap,
  });
  final String name;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: name,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
            border: Border.all(color: SmartCoffeeTokens.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 96,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F8F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 40, color: const Color(0xFF046D57)),
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.homePromoLabel,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: SmartCoffeeTokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
