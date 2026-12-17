import '../../../core/localization/generated/app_localizations.dart';

String? validateFullName(String? value, AppLocalizations localizations) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) {
    return localizations.fullNameRequired;
  }
  if (name.length > 150) {
    return localizations.fullNameTooLong;
  }
  return null;
}

String? validateEmail(String? value, AppLocalizations localizations) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) {
    return localizations.emailRequired;
  }
  if (email.length > 320) {
    return localizations.emailTooLong;
  }
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return localizations.emailInvalid;
  }
  return null;
}

String? validateLoginPassword(String? value, AppLocalizations localizations) {
  if (value == null || value.trim().isEmpty) {
    return localizations.passwordRequired;
  }
  return null;
}

String? validateRegistrationPassword(
  String? value,
  AppLocalizations localizations,
) {
  if (value == null || value.trim().isEmpty) {
    return localizations.passwordRequired;
  }
  if (value.length < 10) {
    return localizations.passwordTooShort;
  }
  if (value.length > 128) {
    return localizations.passwordTooLong;
  }
  return null;
}
