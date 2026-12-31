import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';
import '../../../core/widgets/product_image.dart';
import '../../menu/domain/catalog_models.dart';
import '../../menu/domain/catalog_repository.dart';
import '../../store/application/selected_store_context.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    required this.productId,
    this.storeContext,
    this.catalogRepository,
    super.key,
  });

  final String productId;
  final SelectedStoreContext? storeContext;
  final CatalogRepository? catalogRepository;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _size = 1;
  int _sugar = 1;
  int _ice = 1;
  bool _loading = false;
  bool _hasError = false;
  ProductDetailsResponse? _detail;
  String? _selectedVariantId;
  final Map<String, String> _selectedOptions = {};

  bool get _isLive => widget.catalogRepository != null;

  @override
  void initState() {
    super.initState();
    if (_isLive) {
      _loadDetail();
    }
  }

  Future<void> _loadDetail() async {
    final repo = widget.catalogRepository;
    final storeId = widget.storeContext?.selectedStoreId;
    if (repo == null || storeId == null || storeId.isEmpty) {
      setState(() {
        _loading = false;
        _hasError = storeId == null || storeId.isEmpty;
      });
      return;
    }

    final epoch = widget.storeContext?.selectionEpoch ?? 0;
    setState(() {
      _loading = true;
      _hasError = false;
    });

    try {
      final detail = await repo.getProductDetail(
        storeId: storeId,
        productId: widget.productId,
      );
      if (!mounted) return;
      if ((widget.storeContext?.selectionEpoch ?? 0) != epoch) return;

      String? defaultVariant;
      for (final v in detail.variants) {
        if (v.active && v.orderable) {
          defaultVariant = v.variantId;
          break;
        }
      }
      final defaults = <String, String>{};
      for (final g in detail.customizationGroups) {
        if (g.defaultOptionId != null) {
          defaults[g.groupId] = g.defaultOptionId!;
        }
      }

      setState(() {
        _loading = false;
        _detail = detail;
        _selectedVariantId = defaultVariant;
        _selectedOptions
          ..clear()
          ..addAll(defaults);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _hasError = true;
      });
    }
  }

  void _updateState(VoidCallback fn) => setState(fn);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_isLive) {
      return _buildLiveDetail(context, l10n);
    }
    final (name, icon, heroColor) = switch (widget.productId) {
      'croissant' => (
        l10n.homeProductCroissant,
        Icons.bakery_dining_outlined,
        const Color(0xFFF1E8D8),
      ),
      'tea' => (
        l10n.menuCategoryTea,
        Icons.emoji_food_beverage_outlined,
        const Color(0xFFEAF3EE),
      ),
      'seasonal' => (
        l10n.menuCategorySeasonal,
        Icons.auto_awesome_outlined,
        const Color(0xFFF4D3D5),
      ),
      _ => (
        l10n.homeProductIcedCoffee,
        Icons.local_cafe_outlined,
        const Color(0xFFF1E8D8),
      ),
    };
    return CustomerScaffoldScreen(
      title: l10n.productDetailTitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: heroColor,
              borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 72,
              color: const Color(0xFF046D57),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.productPreviewNotice,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: SmartCoffeeTokens.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          _OptionGroup(
            label: l10n.productSizeLabel,
            options: const ['S', 'M', 'L'],
            selected: _size,
            onSelected: (v) => setState(() => _size = v),
            keyPrefix: 'size',
          ),
          const SizedBox(height: 12),
          _OptionGroup(
            label: l10n.productSugarLabel,
            options: const ['0%', '50%', '100%'],
            selected: _sugar,
            onSelected: (v) => setState(() => _sugar = v),
            keyPrefix: 'sugar',
          ),
          const SizedBox(height: 12),
          _OptionGroup(
            label: l10n.productIceLabel,
            options: [
              l10n.productIceLess,
              l10n.productIceNormal,
              l10n.productIceExtra,
            ],
            selected: _ice,
            onSelected: (v) => setState(() => _ice = v),
            keyPrefix: 'ice',
          ),
          const SizedBox(height: 16),
          PreviewNotice(message: l10n.previewDataNotice),
        ],
      ),
      bottom: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => context.push('/cart'),
          icon: const Icon(Icons.shopping_bag_outlined),
          label: Text(l10n.productAddToCart),
        ),
      ),
    );
  }
}

class _OptionGroup extends StatelessWidget {
  const _OptionGroup({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.keyPrefix,
  });
  final String label;
  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelected;
  final String keyPrefix;
  @override
  Widget build(BuildContext context) {
    return CustomerSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < options.length; i++)
                ChoiceChip(
                  key: ValueKey('$keyPrefix-$i'),
                  label: Text(options[i]),
                  selected: selected == i,
                  onSelected: (_) => onSelected(i),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

extension on _ProductDetailScreenState {
  Widget _buildLiveDetail(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final detail = _detail;
    return CustomerScaffoldScreen(
      title: detail?.name ?? l10n.productDetailTitle,
      body:
          _loading
              ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
              : _hasError || detail == null
              ? Card(
                child: Padding(
                  padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
                  child: Column(
                    children: [
                      Text(l10n.catalogLoadError),
                      const SizedBox(height: SmartCoffeeTokens.spacing8),
                      OutlinedButton(
                        onPressed: _loadDetail,
                        child: Text(l10n.catalogRetry),
                      ),
                    ],
                  ),
                ),
              )
              : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProductImage(
                    imageUrl: detail.imageUrl,
                    width: double.infinity,
                    height: 200,
                  ),
                  const SizedBox(height: SmartCoffeeTokens.spacing16),
                  Text(
                    detail.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: SmartCoffeeTokens.spacing4),
                  Text(
                    '${detail.currencyCode} ${detail.price.toStringAsFixed(2)} • ${detail.orderable ? l10n.catalogAvailable : l10n.catalogUnavailable}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color:
                          detail.orderable
                              ? const Color(0xFF046D57)
                              : const Color(0xFF5F6C68),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (detail.description != null &&
                      detail.description!.isNotEmpty) ...[
                    const SizedBox(height: SmartCoffeeTokens.spacing12),
                    Text(detail.description!),
                  ],
                  if (detail.variants.isNotEmpty) ...[
                    const SizedBox(height: SmartCoffeeTokens.spacing16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final variant in detail.variants)
                          ChoiceChip(
                            label: Text(
                              '${variant.name} (${variant.currencyCode} ${variant.price.toStringAsFixed(2)})',
                            ),
                            selected: _selectedVariantId == variant.variantId,
                            onSelected:
                                variant.active && variant.orderable
                                    ? (_) => _updateState(
                                      () =>
                                          _selectedVariantId =
                                              variant.variantId,
                                    )
                                    : null,
                          ),
                      ],
                    ),
                  ],
                  for (final group in detail.customizationGroups) ...[
                    const SizedBox(height: SmartCoffeeTokens.spacing16),
                    Text(
                      group.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: SmartCoffeeTokens.spacing8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in group.options)
                          ChoiceChip(
                            label: Text(option.name),
                            selected:
                                _selectedOptions[group.groupId] ==
                                option.optionId,
                            onSelected:
                                option.available
                                    ? (_) => _updateState(
                                      () =>
                                          _selectedOptions[group.groupId] =
                                              option.optionId,
                                    )
                                    : null,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: SmartCoffeeTokens.spacing24),
                  ElevatedButton(
                    onPressed: null,
                    child: Text(l10n.productAddToCart),
                  ),
                  const SizedBox(height: SmartCoffeeTokens.spacing8),
                  Text(
                    detail.orderable
                        ? l10n.cartIntegrationUnavailable
                        : l10n.catalogUnavailable,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF5F6C68),
                    ),
                  ),
                ],
                ),
              ),
    );
  }
}
