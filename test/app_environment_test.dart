import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/app/config/app_environment.dart';

void main() {
  test('accepts a valid HTTPS URL and normalizes trailing slashes', () {
    final result = AppEnvironment.validate(
      apiBaseUrl: 'https://api.example.test///',
      environmentName: 'staging',
      releaseMode: true,
    );

    expect(result.isValid, isTrue);
    expect(
      result.environment?.apiBaseUri.toString(),
      'https://api.example.test',
    );
    expect(result.environment?.name, 'staging');
  });

  test('debug accepts HTTP only for an explicitly allowed host', () {
    final result = AppEnvironment.validate(
      apiBaseUrl: 'http://10.0.2.2:8080/',
      environmentName: 'development',
      releaseMode: false,
      allowedDebugHttpHosts: {'10.0.2.2'},
    );

    expect(result.isValid, isTrue);
    expect(result.environment?.apiBaseUri.toString(), 'http://10.0.2.2:8080');
  });

  test('release-style validation rejects HTTP URLs', () {
    final result = AppEnvironment.validate(
      apiBaseUrl: 'http://10.0.2.2:8080',
      environmentName: 'production',
      releaseMode: true,
      allowedDebugHttpHosts: {'10.0.2.2'},
    );

    expect(result.issue, AppEnvironmentIssue.releaseRequiresHttps);
  });

  test('malformed URL is rejected', () {
    final result = AppEnvironment.validate(
      apiBaseUrl: 'not a URL',
      environmentName: 'development',
      releaseMode: false,
    );

    expect(result.issue, AppEnvironmentIssue.malformedApiBaseUrl);
  });

  test('URL with embedded credentials is rejected', () {
    final result = AppEnvironment.validate(
      apiBaseUrl: 'https://user@example.test',
      environmentName: 'development',
      releaseMode: false,
    );

    expect(result.issue, AppEnvironmentIssue.embeddedCredentials);
  });

  test('unapproved debug HTTP host is rejected', () {
    final result = AppEnvironment.validate(
      apiBaseUrl: 'http://192.0.2.1:8080',
      environmentName: 'development',
      releaseMode: false,
      allowedDebugHttpHosts: {'10.0.2.2'},
    );

    expect(result.issue, AppEnvironmentIssue.debugHttpHostNotAllowed);
  });

  test('API base URLs with query or fragment are rejected', () {
    for (final url in [
      'https://api.example.test?key=value',
      'https://api.example.test#fragment',
    ]) {
      final result = AppEnvironment.validate(
        apiBaseUrl: url,
        environmentName: 'test',
        releaseMode: true,
      );
      expect(result.issue, AppEnvironmentIssue.queryOrFragmentNotAllowed);
    }
  });
}
