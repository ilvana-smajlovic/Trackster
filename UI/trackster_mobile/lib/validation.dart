import 'package:trackster_mobile/l10n/app_localizations.dart';

final usernameFormat = RegExp(r'^[A-Za-z0-9._-]{3,30}$');
final emailFormat = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
const maxEmailLength = 254;
const minPasswordLength = 8;
const maxStatusLength = 150;

String? validateUsername(AppLocalizations l10n, String value) =>
    usernameFormat.hasMatch(value.trim()) ? null : l10n.errorUsernameFormat;

String? validateEmail(AppLocalizations l10n, String value) {
  final email = value.trim();
  return email.length <= maxEmailLength && emailFormat.hasMatch(email)
      ? null
      : l10n.errorEmailInvalid;
}

String? validatePassword(AppLocalizations l10n, String value) =>
    value.length >= minPasswordLength ? null : l10n.errorPasswordShort;

String? validateRepeat(AppLocalizations l10n, String password, String repeat) =>
    repeat == password ? null : l10n.errorPasswordMatch;
