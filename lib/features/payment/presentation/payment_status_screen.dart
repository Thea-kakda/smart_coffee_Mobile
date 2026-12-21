import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class PaymentStatusScreen extends StatelessWidget {
  const PaymentStatusScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomerScaffoldScreen(
      title: l10n.paymentStatusTitle,
      showBack: false,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          const SizedBox(height: 24),
          const Icon(
            Icons.check_circle_outline,
            size: 72,
            color: Color(0xFF046D57),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.paymentStatusSuccess,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.paymentStatusPending,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: SmartCoffeeTokens.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          CustomerSectionCard(
            child: Column(
              children: [
                _line(context, l10n.confirmOrderTitle, l10n.homePromoLabel),
                const SizedBox(height: 8),
                _line(context, l10n.deliveryPickup, l10n.paymentStorePreview),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PreviewNotice(message: l10n.previewDataNotice),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/home'),
            child: Text(l10n.paymentStatusBackHome),
          ),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, String l, String r) => Row(
    children: [
      Expanded(child: Text(l)),
      Text(r, style: const TextStyle(color: SmartCoffeeTokens.textSecondary)),
    ],
  );
}
