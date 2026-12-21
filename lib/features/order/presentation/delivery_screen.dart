import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});
  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  int _mode = 0;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomerScaffoldScreen(
      title: l10n.deliveryTitle,
      subtitle: l10n.deliverySubtitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          RadioListTile<int>(
            value: 0,
            groupValue: _mode,
            onChanged: (v) => setState(() => _mode = v ?? 0),
            title: Text(l10n.deliveryPickup),
            subtitle: Text(l10n.storeLocationSubtitle),
          ),
          RadioListTile<int>(
            value: 1,
            groupValue: _mode,
            onChanged: (v) => setState(() => _mode = v ?? 1),
            title: Text(l10n.deliveryDelivery),
            subtitle: Text(l10n.previewActionUnavailable),
          ),
          const SizedBox(height: 12),
          CustomerSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.storeLocationTitle,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  '${l10n.storePreviewToulKork}, ${l10n.storeCityPhnomPenh}',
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
