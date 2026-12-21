import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class ConfirmOrderScreen extends StatelessWidget {
  const ConfirmOrderScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomerScaffoldScreen(
      title: l10n.confirmOrderTitle,
      subtitle: l10n.confirmOrderSubtitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          CustomerSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.deliveryPickup,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.storePreviewToulKork,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.storeOpenLabel}: ${l10n.storeHoursMorningEvening}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: SmartCoffeeTokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CustomerSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.cartTitle,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                _RowLine(
                  left: l10n.homeProductIcedCoffee,
                  right: l10n.homePromoLabel,
                ),
                const SizedBox(height: 8),
                _RowLine(
                  left: l10n.homeProductCroissant,
                  right: l10n.homePromoLabel,
                ),
                const Divider(height: 24),
                _RowLine(
                  left: l10n.orderTotalLabel,
                  right: l10n.homePromoLabel,
                  bold: true,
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
          onPressed: () => context.push('/payment-status'),
          child: Text(l10n.confirmOrderPlaceAction),
        ),
      ),
    );
  }
}

class _RowLine extends StatelessWidget {
  const _RowLine({required this.left, required this.right, this.bold = false});
  final String left;
  final String right;
  final bool bold;
  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
    );
    return Row(
      children: [
        Expanded(child: Text(left, style: style)),
        Text(
          right,
          style: style?.copyWith(color: SmartCoffeeTokens.textSecondary),
        ),
      ],
    );
  }
}
