import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/generated/app_localizations.dart';
import '../application/session_coordinator.dart';
import '../domain/session_state.dart';

final class AuthenticatedSessionScreen extends StatefulWidget {
  const AuthenticatedSessionScreen({required this.session, super.key});

  final SessionCoordinator session;

  @override
  State<AuthenticatedSessionScreen> createState() =>
      _AuthenticatedSessionScreenState();
}

final class _AuthenticatedSessionScreenState
    extends State<AuthenticatedSessionScreen> {
  bool _working = false;

  Future<void> _endSession({required bool allDevices}) async {
    if (_working) return;
    setState(() => _working = true);
    final confirmed =
        allDevices
            ? await widget.session.logoutAll()
            : await widget.session.logout();
    if (!mounted) return;
    setState(() => _working = false);
    if (!confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).sessionRevocationUnconfirmed,
          ),
        ),
      );
    }
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final user = widget.session.state.user;
    final busy =
        _working || widget.session.state.status == SessionStatus.refreshing;
    return Scaffold(
      appBar: AppBar(title: Text(localizations.sessionScreenTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  localizations.sessionAccountLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  user?.fullName ?? '',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(user?.email ?? ''),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: busy ? null : () => _endSession(allDevices: false),
                  child: Text(localizations.logoutButton),
                ),
                OutlinedButton(
                  onPressed: busy ? null : () => _endSession(allDevices: true),
                  child: Text(localizations.logoutAllButton),
                ),
                TextButton(
                  onPressed:
                      busy
                          ? null
                          : () async {
                            final confirmed =
                                await widget.session.switchAccount();
                            if (!context.mounted) return;
                            if (!confirmed) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    localizations.sessionRevocationUnconfirmed,
                                  ),
                                ),
                              );
                            }
                            context.go('/login');
                          },
                  child: Text(localizations.switchAccountButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
