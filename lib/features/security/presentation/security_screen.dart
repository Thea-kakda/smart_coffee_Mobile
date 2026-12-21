import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomerScaffoldScreen(
      title: l10n.securityTitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          CustomerSectionCard(
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('security-change-password'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.lock_outline,
                    color: Color(0xFF046D57),
                  ),
                  title: Text(l10n.securityChangePassword),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/change-password'),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.devices_outlined,
                    color: Color(0xFF046D57),
                  ),
                  title: Text(l10n.securitySessions),
                  subtitle: Text(l10n.previewActionUnavailable),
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
