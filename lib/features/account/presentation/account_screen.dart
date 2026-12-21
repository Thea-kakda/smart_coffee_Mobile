import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget tile(String title, IconData icon, String route, {Key? key}) =>
        ListTile(
          key: key,
          contentPadding: EdgeInsets.zero,
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF4F8F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF046D57)),
          ),
          title: Text(title),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(route),
        );
    return CustomerScaffoldScreen(
      title: l10n.accountTitle,
      body: ListView(
        padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
        children: [
          CustomerSectionCard(
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Color(0xFFE7F2EE),
                  child: Icon(Icons.person_outline, color: Color(0xFF046D57)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.profileTitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.previewDataNotice,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: SmartCoffeeTokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CustomerSectionCard(
            child: Column(
              children: [
                tile(
                  l10n.accountProfile,
                  Icons.person_outline,
                  '/profile',
                  key: const ValueKey('account-profile'),
                ),
                const Divider(height: 1),
                tile(
                  l10n.accountSecurity,
                  Icons.shield_outlined,
                  '/security',
                  key: const ValueKey('account-security'),
                ),
                const Divider(height: 1),
                tile(
                  l10n.accountHelp,
                  Icons.help_outline,
                  '/help-center',
                  key: const ValueKey('account-help'),
                ),
                const Divider(height: 1),
                tile(
                  l10n.accountFeedback,
                  Icons.feedback_outlined,
                  '/feedback',
                  key: const ValueKey('account-feedback'),
                ),
                const Divider(height: 1),
                tile(
                  l10n.accountAbout,
                  Icons.info_outline,
                  '/about',
                  key: const ValueKey('account-about'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
