import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    InputDecoration deco(String label) =>
        InputDecoration(labelText: label, border: const OutlineInputBorder());
    return CustomerScaffoldScreen(
      title: l10n.changePasswordTitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          TextField(
            obscureText: true,
            decoration: deco(l10n.changePasswordCurrent),
          ),
          const SizedBox(height: 12),
          TextField(
            obscureText: true,
            decoration: deco(l10n.changePasswordNew),
          ),
          const SizedBox(height: 12),
          TextField(
            obscureText: true,
            decoration: deco(l10n.changePasswordConfirm),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: null, child: Text(l10n.changePasswordAction)),
          const SizedBox(height: 8),
          const UnavailableActionMessage(),
          const SizedBox(height: 16),
          PreviewNotice(message: l10n.previewDataNotice),
        ],
      ),
    );
  }
}
