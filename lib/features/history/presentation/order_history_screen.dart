import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomerScaffoldScreen(
      title: l10n.orderHistoryTitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          CustomerSectionCard(
            child: Column(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: Color(0xFF046D57),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.orderHistoryEmpty,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PreviewNotice(message: l10n.previewDataNotice),
        ],
      ),
    );
  }
}
