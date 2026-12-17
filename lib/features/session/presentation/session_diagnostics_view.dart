import 'package:flutter/material.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../domain/session_state.dart';

final class SessionDiagnosticsView extends StatelessWidget {
  const SessionDiagnosticsView({required this.session, super.key});

  final SessionState session;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final status = switch (session.status) {
      SessionStatus.unknown => localizations.sessionUnknown,
      SessionStatus.unauthenticated => localizations.sessionUnauthenticated,
      SessionStatus.authenticated => localizations.sessionAuthenticated,
      SessionStatus.refreshing => localizations.sessionRefreshing,
      SessionStatus.recoveryRequired => localizations.sessionRecoveryRequired,
    };

    return Scaffold(
      appBar: AppBar(title: Text(localizations.diagnosticsTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(status, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
