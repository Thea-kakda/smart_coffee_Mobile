import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key});
  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  int _amount = 1;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amounts = const ['\$5', '\$10', '\$20', '\$50'];
    return CustomerScaffoldScreen(
      title: l10n.topUpTitle,
      subtitle: l10n.topUpSubtitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          CustomerSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.topUpAmountLabel,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < amounts.length; i++)
                      ChoiceChip(
                        key: ValueKey('topup-$i'),
                        label: Text(amounts[i]),
                        selected: _amount == i,
                        onSelected: (_) => setState(() => _amount = i),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: null, child: Text(l10n.topUpAction)),
          const SizedBox(height: 8),
          const UnavailableActionMessage(),
          const SizedBox(height: 16),
          PreviewNotice(message: l10n.previewDataNotice),
        ],
      ),
    );
  }
}
