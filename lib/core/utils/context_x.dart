import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// `Fmt` helpers take a locale tag so dates and numbers follow the app language.
  String get localeTag => Localizations.localeOf(this).toLanguageTag();
}
