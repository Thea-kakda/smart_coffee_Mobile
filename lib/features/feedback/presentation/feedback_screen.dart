import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/smart_coffee_theme.dart';
import '../../../core/widgets/customer_scaffold_screen.dart';
import '../../../core/widgets/customer_ui_components.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _messageCtrl = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomerScaffoldScreen(
      title: l10n.feedbackTitle,
      subtitle: l10n.feedbackSubtitle,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(SmartCoffeeTokens.spacing16),
          children: [
            CustomerSectionCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < _rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: SmartCoffeeTokens.caramel,
                      size: 32,
                    ),
                    onPressed: () => setState(() => _rating = index + 1),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _messageCtrl,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: l10n.feedbackMessageLabel,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
              validator:
                  (v) =>
                      (v == null || v.trim().isEmpty)
                          ? l10n.feedbackMessageLabel
                          : null,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: null,
              child: Text(l10n.feedbackSubmitAction),
            ),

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
