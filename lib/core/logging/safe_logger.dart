import 'package:flutter/foundation.dart';

import '../security/sensitive_value_redactor.dart';

final class SafeLogger {
  const SafeLogger({this.enabled = true});

  final bool enabled;

  void debug(String message, {Map<String, Object?> context = const {}}) {
    _write('DEBUG', message, context);
  }

  void error(String message, {Map<String, Object?> context = const {}}) {
    _write('ERROR', message, context);
  }

  void _write(String level, String message, Map<String, Object?> context) {
    if (!enabled || !kDebugMode) {
      return;
    }
    final safeMessage = SensitiveValueRedactor.redactString(message);
    final safeContext = SensitiveValueRedactor.redactValue(context);
    debugPrint('$level $safeMessage $safeContext');
  }
}
