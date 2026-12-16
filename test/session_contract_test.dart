import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/features/session/domain/session_state.dart';

void main() {
  test('session starts unknown', () {
    expect(SessionState.unknown.status, SessionStatus.unknown);
  });

  test('clearing a session yields unauthenticated state', () {
    expect(
      SessionState.unknown.afterClear().status,
      SessionStatus.unauthenticated,
    );
  });

  test('Phase 1A session source contains no credential persistence', () {
    final sourceDirectory = Directory('lib/features/session');
    final source = sourceDirectory
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .map((file) => file.readAsStringSync())
        .join('\n');

    expect(
      RegExp(
        r'accessToken|refreshToken|SharedPreferences|flutter_secure_storage',
        caseSensitive: false,
      ).hasMatch(source),
      isFalse,
    );
  });
}
