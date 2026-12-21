import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({required this.productId, super.key});
  final String productId;
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _size = 1;
  int _sugar = 1;
  int _ice = 1;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
