import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/product_image.dart';
import '../../menu/domain/catalog_models.dart';
import '../../menu/domain/catalog_repository.dart';
import '../../store/application/selected_store_context.dart';
import '../../store/domain/store_repository.dart';
import '../../store/presentation/selected_store_bar.dart';

const _homeTeal = Color(0xFF046D57);
const _homeTealDeep = Color(0xFF0B715C);
const _homeGold = Color(0xFFD8C062);
const _homeBlush = Color(0xFFE38B91);
const _homeBlushSoft = Color(0xFFF4D3D5);
const _homePreviewSurface = Color(0xFFEFF2EE);
const _homeWhiteMist = Color(0x14FFFFFF);
const _homeWhiteSoft = Color(0xD9FFFFFF);

final class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.storeContext,
    this.storeRepository,
    this.catalogRepository,
  });

  final SelectedStoreContext? storeContext;
  final StoreRepository? storeRepository;
  final CatalogRepository? catalogRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

final class _HomeScreenState extends State<HomeScreen> {
  bool _loading = false;
  bool _hasError = false;
  List<ProductSummaryResponse> _products = const [];
  int _lastLoadedEpoch = -1;
  bool _restoringStore = false;

  bool get _isLive => widget.catalogRepository != null;

  @override
  void initState() {
    super.initState();
    widget.storeContext?.addListener(_onStoreChanged);
    if (_isLive) {
      _loadHomeCatalog();
    }
  }

  @override
  void dispose() {
    widget.storeContext?.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (!_isLive || _restoringStore) return;
    final epoch = widget.storeContext?.selectionEpoch ?? 0;
    if (epoch != _lastLoadedEpoch) {
      _loadHomeCatalog();
    }
  }

  Future<void> _loadHomeCatalog() async {
    final catalogRepo = widget.catalogRepository;
    if (catalogRepo == null) return;
    final storeCtx = widget.storeContext;

    setState(() {
      _loading = true;
      _hasError = false;
    });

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
          _products = const [];
        });
        return;
      }

      final epoch = storeCtx?.selectionEpoch ?? 0;
      _lastLoadedEpoch = epoch;
      final page = await catalogRepo.listCatalog(
        storeId: storeId,
        page: 0,
        size: 6,
      );
      if (!mounted) return;
      if ((storeCtx?.selectionEpoch ?? 0) != epoch) return;

      setState(() {
        _loading = false;
        _products = page.items;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _hasError = true;
      });
    }
  }

  void _openStoreLocation() {
    context.push('/store-location');
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      key: const ValueKey('home-screen'),
      backgroundColor: SmartCoffeeTokens.warmSurface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth =
                constraints.maxWidth > 600 ? 600.0 : constraints.maxWidth;
            final sectionWidth = maxWidth - (SmartCoffeeTokens.spacing16 * 2);
            final productCardWidth =
                sectionWidth >= 330
                    ? (sectionWidth - SmartCoffeeTokens.spacing12) / 2
                    : sectionWidth;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        key: const ValueKey('home-content'),
                        padding: EdgeInsets.zero,
                        children: [
                          _HomeHeader(localizations: localizations),
                          Padding(
                            padding: const EdgeInsets.all(
                              SmartCoffeeTokens.spacing16,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _HomePromoCard(localizations: localizations),
                                const SizedBox(
                                  height: SmartCoffeeTokens.spacing24,
                                ),
                                _HomeQuickActions(localizations: localizations),
                                const SizedBox(
                                  height: SmartCoffeeTokens.spacing24,
                                ),
                                if (_isLive &&
                                    (widget.storeContext?.hasSelectedStore ??
                                        false)) ...[
                                  SelectedStoreBar(
                                    key: const ValueKey(
                                      'home-selected-store-bar',
                                    ),
                                    storeName:
                                        widget
                                            .storeContext!
                                            .selectedStore!
                                            .storeName,
                                    changeStoreButtonKey: const ValueKey(
                                      'home-change-store',
                                    ),
                                    onChangeStore: _openStoreLocation,
                                  ),
                                  const SizedBox(
                                    height: SmartCoffeeTokens.spacing16,
                                  ),
                                ],
                                _isLive
                                    ? _LiveHomeFeaturedSection(
                                      localizations: localizations,
                                      cardWidth: productCardWidth,
                                      loading: _loading,
                                      hasError: _hasError,
                                      hasStore:
                                          widget
                                              .storeContext
                                              ?.hasSelectedStore ??
                                          false,
                                      products: _products,
                                      onRetry: _loadHomeCatalog,
                                      onSelectStore: _openStoreLocation,
                                      onChangeStore: _openStoreLocation,
                                    )
                                    : _HomeFeaturedSection(
                                      localizations: localizations,
                                      cardWidth: productCardWidth,
                                    ),
                                const SizedBox(
                                  height: SmartCoffeeTokens.spacing16,
                                ),
                                _HomePreviewNotice(
                                  text: localizations.homePreviewNotice,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    _HomeBottomNavigation(
                      localizations: localizations,
                      onSelected: (index) {
                        switch (index) {
                          case 0:
                            context.go('/home');
                            break;
                          case 1:
                            context.go('/menu');
                            break;
                          case 2:
                            context.go('/order-history');
                            break;
                          case 3:
                            context.go('/account');
                            break;
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

final class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('home-header'),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _homeTeal,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(SmartCoffeeTokens.radius),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        SmartCoffeeTokens.spacing16,
        SmartCoffeeTokens.spacing16,
        SmartCoffeeTokens.spacing16,
        SmartCoffeeTokens.spacing24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: SmartCoffeeTokens.touchTarget,
                height: SmartCoffeeTokens.touchTarget,
                decoration: const BoxDecoration(
                  color: _homeWhiteMist,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.local_cafe_outlined,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: SmartCoffeeTokens.spacing12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        localizations.homeTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: SmartCoffeeTokens.spacing4),
                    Text(
                      localizations.homeGreeting,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _homeWhiteSoft,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('home-notifications-preview'),
                tooltip: localizations.homeNotificationsTooltip,
                icon: const Icon(Icons.notifications_none, color: Colors.white),
                onPressed: null,
              ),
            ],
          ),
          const SizedBox(height: SmartCoffeeTokens.spacing16),
          Container(
            key: const ValueKey('home-search-preview'),
            padding: const EdgeInsets.symmetric(
              horizontal: SmartCoffeeTokens.spacing12,
              vertical: SmartCoffeeTokens.spacing12,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: _homeTeal, size: 20),
                const SizedBox(width: SmartCoffeeTokens.spacing12),
                Expanded(
                  child: Text(
                    localizations.homeSearchHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SmartCoffeeTokens.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Icon(Icons.tune_outlined, color: _homeTeal, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _HomePromoCard extends StatelessWidget {
  const _HomePromoCard({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      key: const ValueKey('home-promo-card'),
      borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
      child: Container(
        constraints: const BoxConstraints(minHeight: 156),
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_homeTealDeep, _homeTeal],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              right: -28,
              bottom: -44,
              child: Icon(Icons.local_cafe, size: 140, color: _homeWhiteMist),
            ),
            const Positioned(
              right: SmartCoffeeTokens.spacing16,
              top: SmartCoffeeTokens.spacing16,
              child: Icon(Icons.coffee, size: 36, color: _homeGold),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SmartCoffeeTokens.spacing8,
                    vertical: SmartCoffeeTokens.spacing4,
                  ),
                  decoration: BoxDecoration(
                    color: _homeWhiteMist,
                    borderRadius: BorderRadius.circular(
                      SmartCoffeeTokens.spacing8,
                    ),
                  ),
                  child: Text(
                    localizations.homePromoLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: SmartCoffeeTokens.spacing12),
                Text(
                  localizations.homePromoTitle,
                  maxLines: 2,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: SmartCoffeeTokens.spacing8),
                Text(
                  localizations.homePromoBody,
                  maxLines: 3,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: _homeWhiteSoft,
                  ),
                ),
                const SizedBox(height: SmartCoffeeTokens.spacing16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SmartCoffeeTokens.spacing12,
                    vertical: SmartCoffeeTokens.spacing8,
                  ),
                  decoration: BoxDecoration(
                    color: _homeGold,
                    borderRadius: BorderRadius.circular(
                      SmartCoffeeTokens.spacing12,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          localizations.homePromoAction,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: SmartCoffeeTokens.coffeeBrown,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: SmartCoffeeTokens.coffeeBrown,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _HomeQuickActions extends StatelessWidget {
  const _HomeQuickActions({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _HomeQuickAction(
            actionKey: const ValueKey('home-quick-coffee'),
            icon: Icons.local_cafe_outlined,
            color: _homeTeal,
            label: localizations.homeQuickCoffee,
            onTap: () => context.go('/menu'),
          ),
        ),
        Expanded(
          child: _HomeQuickAction(
            actionKey: const ValueKey('home-quick-bakery'),
            icon: Icons.cake_outlined,
            color: SmartCoffeeTokens.caramel,
            label: localizations.homeQuickBakery,
            onTap: () => context.go('/menu'),
          ),
        ),
        Expanded(
          child: _HomeQuickAction(
            actionKey: const ValueKey('home-quick-coupon'),
            icon: Icons.confirmation_number_outlined,
            color: _homeBlush,
            label: localizations.homeQuickCoupon,
            onTap: () => context.push('/coupons'),
          ),
        ),
        Expanded(
          child: _HomeQuickAction(
            actionKey: const ValueKey('home-quick-membership'),
            icon: Icons.workspace_premium_outlined,
            color: _homeTealDeep,
            label: localizations.homeQuickMembership,
            onTap: () => context.push('/membership'),
          ),
        ),
      ],
    );
  }
}

final class _HomeQuickAction extends StatelessWidget {
  const _HomeQuickAction({
    required this.actionKey,
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final Key actionKey;
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      key: actionKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: SmartCoffeeTokens.touchTarget,
              height: SmartCoffeeTokens.touchTarget,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
                border: Border.all(color: SmartCoffeeTokens.border),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: SmartCoffeeTokens.spacing8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: SmartCoffeeTokens.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _HomeFeaturedSection extends StatelessWidget {
  const _HomeFeaturedSection({
    required this.localizations,
    required this.cardWidth,
  });

  final AppLocalizations localizations;
  final double cardWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              flex: 3,
              child: Semantics(
                header: true,
                child: Text(
                  localizations.homeFeaturedTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: SmartCoffeeTokens.coffeeBrown,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: SmartCoffeeTokens.spacing8),
            Flexible(
              flex: 2,
              child: Text(
                localizations.homePromoLabel,
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: SmartCoffeeTokens.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: SmartCoffeeTokens.spacing12),
        Wrap(
          spacing: SmartCoffeeTokens.spacing12,
          runSpacing: SmartCoffeeTokens.spacing12,
          children: [
            SizedBox(
              width: cardWidth,
              child: _HomeProductCard(
                cardKey: const ValueKey('home-product-iced-coffee'),
                label: localizations.homeProductIcedCoffee,
                previewLabel: localizations.homePromoLabel,
                icon: Icons.local_cafe_outlined,
                imageColor: _homeBlushSoft,
                iconColor: _homeBlush,
                onTap: () => context.push('/product/iced-coffee'),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _HomeProductCard(
                cardKey: const ValueKey('home-product-croissant'),
                label: localizations.homeProductCroissant,
                previewLabel: localizations.homePromoLabel,
                icon: Icons.cake_outlined,
                imageColor: const Color(0xFFF1E8D8),
                iconColor: SmartCoffeeTokens.caramel,
                onTap: () => context.push('/product/croissant'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

final class _HomeProductCard extends StatelessWidget {
  const _HomeProductCard({
    required this.cardKey,
    required this.label,
    required this.previewLabel,
    required this.icon,
    required this.imageColor,
    required this.iconColor,
    required this.onTap,
  });

  final Key cardKey;
  final String label;
  final String previewLabel;
  final IconData icon;
  final Color imageColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      key: cardKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
          border: Border.all(color: SmartCoffeeTokens.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 88,
              decoration: BoxDecoration(
                color: imageColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(SmartCoffeeTokens.radius - 1),
                ),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 40, color: iconColor),
            ),
            Padding(
              padding: const EdgeInsets.all(SmartCoffeeTokens.spacing12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: SmartCoffeeTokens.coffeeBrown,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: SmartCoffeeTokens.spacing4),
                  Text(
                    previewLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: SmartCoffeeTokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _HomePreviewNotice extends StatelessWidget {
  const _HomePreviewNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      key: const ValueKey('home-preview-notice'),
      padding: const EdgeInsets.all(SmartCoffeeTokens.spacing12),
      decoration: BoxDecoration(
        color: _homePreviewSurface,
        borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
        border: Border.all(color: SmartCoffeeTokens.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: _homeTeal, size: 18),
          const SizedBox(width: SmartCoffeeTokens.spacing12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: SmartCoffeeTokens.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _HomeBottomNavigation extends StatelessWidget {
  const _HomeBottomNavigation({
    required this.localizations,
    required this.onSelected,
  });

  final AppLocalizations localizations;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('home-bottom-navigation'),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: SmartCoffeeTokens.border)),
      ),
      child: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: onSelected,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE3EFEA),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 0,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: localizations.homeNavHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            label: localizations.homeNavMenu,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            label: localizations.homeNavOrders,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            label: localizations.homeNavAccount,
          ),
        ],
      ),
    );
  }
}

final class _LiveHomeFeaturedSection extends StatelessWidget {
  const _LiveHomeFeaturedSection({
    required this.localizations,
    required this.cardWidth,
    required this.loading,
    required this.hasError,
    required this.hasStore,
    required this.products,
    required this.onRetry,
    required this.onSelectStore,
    required this.onChangeStore,
  });

  final AppLocalizations localizations;
  final double cardWidth;
  final bool loading;
  final bool hasError;
  final bool hasStore;
  final List<ProductSummaryResponse> products;
  final VoidCallback onRetry;
  final VoidCallback onSelectStore;
  final VoidCallback onChangeStore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                localizations.homeFeaturedTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.go('/menu'),
              child: Text(localizations.menuTitle),
            ),
          ],
        ),
        const SizedBox(height: SmartCoffeeTokens.spacing12),
        if (loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (hasError)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
              child: Column(
                children: [
                  Text(localizations.catalogLoadError),
                  const SizedBox(height: SmartCoffeeTokens.spacing8),
                  OutlinedButton(
                    onPressed: onRetry,
                    child: Text(localizations.catalogRetry),
                  ),
                ],
              ),
            ),
          )
        else if (!hasStore)
          Card(
            key: const ValueKey('home-no-store'),
            child: Padding(
              padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
              child: Column(
                children: [
                  Text(
                    localizations.noStoreSelected,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: SmartCoffeeTokens.spacing8),
                  Text(
                    localizations.catalogSelectStorePrompt,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: SmartCoffeeTokens.spacing12),
                  OutlinedButton(
                    key: const ValueKey('home-select-store'),
                    onPressed: onSelectStore,
                    child: Text(localizations.storeSelectAction),
                  ),
                ],
              ),
            ),
          )
        else if (products.isEmpty)
          Card(
            key: const ValueKey('home-empty-store'),
            child: Padding(
              padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
              child: Column(
                children: [
                  Text(localizations.catalogEmpty, textAlign: TextAlign.center),
                  const SizedBox(height: SmartCoffeeTokens.spacing12),
                  OutlinedButton(
                    key: const ValueKey('home-empty-change-store'),
                    onPressed: onChangeStore,
                    child: Text(localizations.storeChangeAction),
                  ),
                ],
              ),
            ),
          )
        else
          Wrap(
            spacing: SmartCoffeeTokens.spacing12,
            runSpacing: SmartCoffeeTokens.spacing12,
            children: products
                .map(
                  (product) => SizedBox(
                    width: cardWidth,
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap:
                            () => context.push('/product/${product.productId}'),
                        child: Padding(
                          padding: const EdgeInsets.all(
                            SmartCoffeeTokens.spacing12,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ProductImage(
                                imageUrl: product.imageUrl,
                                width: double.infinity,
                                height: 100,
                              ),
                              const SizedBox(
                                height: SmartCoffeeTokens.spacing8,
                              ),
                              Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                product.categoryName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF5F6C68),
                                ),
                              ),
                              const SizedBox(
                                height: SmartCoffeeTokens.spacing4,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      '${product.currencyCode} ${product.price.toStringAsFixed(2)}',
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: _homeTeal,
                                          ),
                                    ),
                                  ),
                                  Icon(
                                    product.orderable
                                        ? Icons.check_circle_outline
                                        : Icons.block_outlined,
                                    size: 16,
                                    color:
                                        product.orderable
                                            ? _homeTeal
                                            : const Color(0xFF5F6C68),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
      ],
    );
  }
}
