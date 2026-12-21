import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomerScaffoldScreen(
      title: l10n.profileTitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          const Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFFE7F2EE),
              child: Icon(
                Icons.person_outline,
                size: 36,
                color: Color(0xFF046D57),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _field(context, l10n.profileNameLabel, l10n.homePromoLabel),
          const SizedBox(height: 12),
          _field(context, l10n.profileEmailLabel, l10n.homePromoLabel),
          const SizedBox(height: 12),
          _field(context, l10n.profilePhoneLabel, l10n.homePromoLabel),
          const SizedBox(height: 16),
          FilledButton(onPressed: null, child: Text(l10n.profileSaveAction)),
          const SizedBox(height: 8),
          const UnavailableActionMessage(),
          const SizedBox(height: 16),
          PreviewNotice(message: l10n.previewDataNotice),
        ],
      ),
    );
  }

  Widget _field(BuildContext context, String label, String value) =>
      CustomerSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: SmartCoffeeTokens.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      );
}
