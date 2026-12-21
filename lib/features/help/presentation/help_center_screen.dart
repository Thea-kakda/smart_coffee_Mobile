import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final faqs = [
      (l10n.helpFaqOrderQuestion, l10n.helpFaqOrderAnswer),
      (l10n.helpFaqHoursQuestion, l10n.helpFaqHoursAnswer),
      (l10n.helpFaqSupportQuestion, l10n.helpFaqSupportAnswer),
    ];
    return CustomerScaffoldScreen(
      title: l10n.helpCenterTitle,
      subtitle: l10n.helpCenterSubtitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          for (final f in faqs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CustomerSectionCard(
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 8),
                  title: Text(
                    f.$1,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(f.$2),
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
