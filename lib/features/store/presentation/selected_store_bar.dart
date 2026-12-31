import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';

final class SelectedStoreBar extends StatelessWidget {
  const SelectedStoreBar({
    super.key,
    required this.storeName,
    required this.changeStoreButtonKey,
    required this.onChangeStore,
  });

  final String storeName;
  final Key changeStoreButtonKey;
  final VoidCallback onChangeStore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final storeInfo = Row(
      children: [
        const Icon(Icons.storefront_outlined, color: Color(0xFF046D57)),
        const SizedBox(width: SmartCoffeeTokens.spacing12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.selectedStoreLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: SmartCoffeeTokens.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                storeName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
    final changeButton = TextButton(
      key: changeStoreButtonKey,
      onPressed: onChangeStore,
      child: Text(l10n.storeChangeAction),
    );

    return Container(
      padding: const EdgeInsets.all(SmartCoffeeTokens.spacing12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8F6),
        borderRadius: BorderRadius.circular(SmartCoffeeTokens.radius),
        border: Border.all(color: SmartCoffeeTokens.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stackActions =
              constraints.maxWidth < 340 ||
              MediaQuery.textScalerOf(context).scale(1) > 1.3;
          if (stackActions) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                storeInfo,
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: changeButton,
                ),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: storeInfo),
              const SizedBox(width: SmartCoffeeTokens.spacing8),
              changeButton,
            ],
          );
        },
      ),
    );
  }
}
