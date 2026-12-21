import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  int _selected = 0;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
