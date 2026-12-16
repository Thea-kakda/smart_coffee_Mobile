abstract final class SensitiveValueRedactor {
  static const _redacted = '[REDACTED]';
  static const _maxDepth = 5;
  static const _maxCollectionEntries = 20;
  static const _maxStringLength = 1000;

  static final _bearerPattern = RegExp(
    r'\bBearer\s+[A-Za-z0-9._~+/-]+=*',
    caseSensitive: false,
  );
  static final _sensitiveAssignmentPattern = RegExp(
    r'''((?:authorization|proxy[_-]?authorization|set[_-]?cookie|cookie|password|access[_-]?token|refresh[_-]?token|token|secret|api[_-]?key)\s*["']?\s*[:=]\s*["']?)[^,"'\s}&]+(["']?)''',
    caseSensitive: false,
  );
  static final _queryValuePattern = RegExp(r'([?&][^=&#\s]+)=([^&#\s]*)');

  static Map<String, String> redactHeaders(Map<String, String> headers) {
    return Map.unmodifiable({
      for (final entry in headers.entries)
        entry.key:
            _isSensitiveKey(entry.key) ? _redacted : redactString(entry.value),
    });
  }

  static Object? redactValue(Object? value, {String? key, int depth = 0}) {
    if (key != null && _isSensitiveKey(key)) {
      return _redacted;
    }
    if (depth >= _maxDepth) {
      return '[TRUNCATED]';
    }
    if (value == null || value is bool || value is num) {
      return value;
    }
    if (value is String) {
      return redactString(value);
    }
    if (value is Map<Object?, Object?>) {
      final result = <String, Object?>{};
      var count = 0;
      for (final entry in value.entries) {
        if (count >= _maxCollectionEntries) {
          result['...'] = '[TRUNCATED]';
          break;
        }
        final entryKey = entry.key;
        final safeKey = entryKey is String ? entryKey : '<non-string-key>';
        result[safeKey] = redactValue(
          entry.value,
          key: entryKey is String ? entryKey : null,
          depth: depth + 1,
        );
        count++;
      }
      return Map<String, Object?>.unmodifiable(result);
    }
    if (value is Iterable<Object?>) {
      final result = <Object?>[];
      final iterator = value.iterator;
      while (result.length < _maxCollectionEntries && iterator.moveNext()) {
        result.add(redactValue(iterator.current, depth: depth + 1));
      }
      if (iterator.moveNext()) {
        result.add('[TRUNCATED]');
      }
      return List<Object?>.unmodifiable(result);
    }
    return '<${value.runtimeType}>';
  }

  static String redactString(String value) {
    var safe = value
        .replaceAll(_bearerPattern, 'Bearer $_redacted')
        .replaceAllMapped(
          _sensitiveAssignmentPattern,
          (match) => '${match.group(1)}$_redacted${match.group(2)}',
        )
        .replaceAllMapped(
          _queryValuePattern,
          (match) => '${match.group(1)}=$_redacted',
        );
    if (safe.length > _maxStringLength) {
      safe = '${safe.substring(0, _maxStringLength)}[TRUNCATED]';
    }
    return safe;
  }

  static bool _isSensitiveKey(String key) {
    final normalized = key.toLowerCase().replaceAll(RegExp(r'[-_\s]'), '');
    return normalized.contains('authorization') ||
        normalized.contains('cookie') ||
        normalized.contains('password') ||
        normalized.contains('token') ||
        normalized.contains('secret') ||
        normalized.contains('apikey');
  }
}
