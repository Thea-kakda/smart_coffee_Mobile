import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class StoreLocationScreen extends StatelessWidget {
  const StoreLocationScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stores = [
      (
        l10n.storePreviewToulKork,
        l10n.storeCityPhnomPenh,
        l10n.storeHoursMorningEvening,
      ),
      (l10n.storePreviewBkk1, l10n.storeCityPhnomPenh, l10n.storeHoursLate),
      (
        l10n.storePreviewSiemReap,
        l10n.storeCitySiemReap,
        l10n.storeHoursSiemReap,
      ),
    ];
    return CustomerScaffoldScreen(
      title: l10n.storeLocationTitle,
      subtitle: l10n.storeLocationSubtitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFFE7F2EE),
              borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
              border: Border.all(color: SmartCoffeeTokens.border),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.map_outlined,
                  size: 48,
                  color: Color(0xFF046D57),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.storeLocationTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final s in stores)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CustomerSectionCard(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F8F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.storefront_outlined,
                        color: Color(0xFF046D57),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.$1,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.$2,
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(
                              color: SmartCoffeeTokens.textSecondary,
                            ),
                          ),
                          Text(
                            '${l10n.storeOpenLabel}: ${s.$3}',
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
          PreviewNotice(message: l10n.previewDataNotice),
        ],
      ),
    );
  }
}
