import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';
import '../../../core/widgets/smart_coffee_brand.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomerScaffoldScreen(
      title: l10n.aboutUsTitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          const CustomerSectionCard(child: SmartCoffeeBrand()),
          const SizedBox(height: 16),
          CustomerSectionCard(
            child: Text(
              l10n.aboutUsBody,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 16),
          PreviewNotice(message: l10n.previewDataNotice),
        ],
      ),
    );
  }
}
