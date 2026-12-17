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

  test('session sources do not use SharedPreferences or token logging', () {
    final sourceDirectory = Directory('lib/features/session');
    final source = sourceDirectory
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .map((file) => file.readAsStringSync())
        .join('\n');

    expect(source.toLowerCase(), isNot(contains('sharedpreferences')));
    expect(source.toLowerCase(), isNot(contains('print(')));
    expect(source, contains('class SessionCoordinator'));
  });
}
