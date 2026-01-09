import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Localizations for the promo carousel package
class PromoLocalizations {
  /// Constructor
  PromoLocalizations(this.locale);

  /// Locale
  final Locale locale;

  /// Returns the localizations for the given context
  static PromoLocalizations? of(BuildContext context) {
    return Localizations.of<PromoLocalizations>(context, PromoLocalizations);
  }

  static const _localizedValues = {
    'en': {
      'skip': 'Skip',
      'dontShowAgain': "Don't show again",
      'close': 'Close',
    },
    'my': {
      'skip': 'ကျော်သွားပါ',
      'dontShowAgain': "ထပ်မပြပါနဲ့",
      'close': 'ပိတ်ရန်',
    },
  };

  /// Skip button text
  String get skip =>
      _localizedValues[locale.languageCode]?['skip'] ??
      _localizedValues['en']!['skip']!;

  /// Don't show again button text
  String get dontShowAgain =>
      _localizedValues[locale.languageCode]?['dontShowAgain'] ??
      _localizedValues['en']!['dontShowAgain']!;

  /// Close button text
  String get close =>
      _localizedValues[locale.languageCode]?['close'] ??
      _localizedValues['en']!['close']!;
}

/// Localizations delegate for the promo carousel package
class PromoLocalizationsDelegate
    extends LocalizationsDelegate<PromoLocalizations> {
  /// Constructor
  const PromoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'my'].contains(locale.languageCode);

  @override
  Future<PromoLocalizations> load(Locale locale) =>
      SynchronousFuture<PromoLocalizations>(PromoLocalizations(locale));

  @override
  bool shouldReload(PromoLocalizationsDelegate old) => false;
}
