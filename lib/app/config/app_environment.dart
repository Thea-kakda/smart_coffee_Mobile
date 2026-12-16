import 'package:flutter/foundation.dart';

enum AppEnvironmentIssue {
  missingApiBaseUrl,
  malformedApiBaseUrl,
  unsupportedScheme,
  embeddedCredentials,
  queryOrFragmentNotAllowed,
  releaseRequiresHttps,
  debugHttpHostNotAllowed,
  invalidEnvironmentName,
}

final class AppEnvironment {
  const AppEnvironment._({required this.apiBaseUri, required this.name});

  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _environmentName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );
  static const _allowedHttpHosts = String.fromEnvironment(
    'API_ALLOWED_HTTP_HOSTS',
  );

  final Uri apiBaseUri;
  final String name;

  static AppEnvironmentResult fromEnvironment() {
    final allowedHosts =
        _allowedHttpHosts
            .split(',')
            .map((host) => host.trim().toLowerCase())
            .where((host) => host.isNotEmpty)
            .toSet();

    return validate(
      apiBaseUrl: _apiBaseUrl,
      environmentName: _environmentName,
      releaseMode: kReleaseMode || kProfileMode,
      allowedDebugHttpHosts: allowedHosts,
    );
  }

  static AppEnvironmentResult validate({
    required String apiBaseUrl,
    required String environmentName,
    required bool releaseMode,
    Set<String> allowedDebugHttpHosts = const {},
  }) {
    final normalizedName = environmentName.trim();
    if (!RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(normalizedName)) {
      return const AppEnvironmentResult.invalid(
        AppEnvironmentIssue.invalidEnvironmentName,
      );
    }

    final input = apiBaseUrl.trim();
    if (input.isEmpty) {
      return const AppEnvironmentResult.invalid(
        AppEnvironmentIssue.missingApiBaseUrl,
      );
    }

    final uri = Uri.tryParse(input);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) {
      return const AppEnvironmentResult.invalid(
        AppEnvironmentIssue.malformedApiBaseUrl,
      );
    }
    if (uri.userInfo.isNotEmpty) {
      return const AppEnvironmentResult.invalid(
        AppEnvironmentIssue.embeddedCredentials,
      );
    }
    if (uri.hasQuery || uri.hasFragment) {
      return const AppEnvironmentResult.invalid(
        AppEnvironmentIssue.queryOrFragmentNotAllowed,
      );
    }

    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'https' && scheme != 'http') {
      return const AppEnvironmentResult.invalid(
        AppEnvironmentIssue.unsupportedScheme,
      );
    }
    if (scheme == 'http') {
      if (releaseMode) {
        return const AppEnvironmentResult.invalid(
          AppEnvironmentIssue.releaseRequiresHttps,
        );
      }
      final allowedHosts =
          allowedDebugHttpHosts
              .map((host) => host.trim().toLowerCase())
              .where((host) => host.isNotEmpty)
              .toSet();
      if (!allowedHosts.contains(uri.host.toLowerCase())) {
        return const AppEnvironmentResult.invalid(
          AppEnvironmentIssue.debugHttpHostNotAllowed,
        );
      }
    }

    final normalizedPath = uri.path.replaceFirst(RegExp(r'/+$'), '');
    final normalizedUri = uri.replace(scheme: scheme, path: normalizedPath);
    return AppEnvironmentResult.valid(
      AppEnvironment._(apiBaseUri: normalizedUri, name: normalizedName),
    );
  }
}

final class AppEnvironmentResult {
  const AppEnvironmentResult.valid(AppEnvironment value)
    : environment = value,
      issue = null;

  const AppEnvironmentResult.invalid(AppEnvironmentIssue value)
    : environment = null,
      issue = value;

  final AppEnvironment? environment;
  final AppEnvironmentIssue? issue;

  bool get isValid => environment != null;
}
