import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (
        l10n.homeProductIcedCoffee,
        l10n.cartIcedCoffeeOptions,
        Icons.local_cafe_outlined,
      ),
      (
        l10n.homeProductCroissant,
        l10n.cartCroissantPreview,
        Icons.bakery_dining_outlined,
      ),
    ];
    return CustomerScaffoldScreen(
      title: l10n.cartTitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CustomerSectionCard(
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F8F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.$3,
                        color: const Color(0xFF046D57),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$1,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.$2,
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(
                              color: SmartCoffeeTokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          CustomerSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.confirmOrderTitle,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.previewActionUnavailable,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: SmartCoffeeTokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PreviewNotice(message: l10n.previewDataNotice),
        ],
      ),
      bottom: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.push('/confirm-order'),
          child: Text(l10n.cartCheckoutAction),
        ),
      ),
    );
  }
}
