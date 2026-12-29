import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomerScaffoldScreen(
      title: l10n.profileTitle,
      body: Form(
        key: _formKey,
        child: ListView(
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
            TextFormField(
              controller: _nameCtrl,
              maxLength: 150,
              decoration: InputDecoration(
                labelText: l10n.profileNameLabel,
                prefixIcon: const Icon(Icons.person_outline),
                border: const OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return l10n.profileNameLabel;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              maxLength: 320,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: l10n.profileEmailLabel,
                prefixIcon: const Icon(Icons.email_outlined),
                border: const OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || !v.contains('@')) {
                  return l10n.profileEmailLabel;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.profilePhoneLabel,
                prefixIcon: const Icon(Icons.phone_outlined),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: null, child: Text(l10n.profileSaveAction)),

            const SizedBox(height: 8),
            const UnavailableActionMessage(),
            const SizedBox(height: 16),
            PreviewNotice(message: l10n.previewDataNotice),
          ],
        ),
      ),
    );
  }
}
