import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Localizations for the promo carousel package
class PromoLocalizations {
  /// Constructor
  PromoLocalizations(this.locale);

  /// Locale
  final Locale locale;

  /// Returns the localizations for the given context
  ///
  /// Falls back to a default instance if no delegate is found in the tree,
  /// using the system locale or English as a last resort.
  static PromoLocalizations of(BuildContext context) {
    return Localizations.of<PromoLocalizations>(context, PromoLocalizations) ??
        PromoLocalizations(
          Localizations.maybeLocaleOf(context) ?? const Locale('en'),
        );
  }

  static const _localizedValues = {
    'en': {
      'skip': 'Skip',
      'dontShowAgain': "Don't show again",
      'close': 'Close',
    },
    'my': {
      'skip': 'ကျော်သွားပါ',
      'dontShowAgain': 'ထပ်မပြပါနဲ့',
      'close': 'ပိတ်ရန်',
    },
    'es': {
      'skip': 'Saltar',
      'dontShowAgain': 'No volver a mostrar',
      'close': 'Cerrar',
    },
    'fr': {
      'skip': 'Passer',
      'dontShowAgain': 'Ne plus afficher',
      'close': 'Fermer',
    },
    'de': {
      'skip': 'Überspringen',
      'dontShowAgain': 'Nicht mehr anzeigen',
      'close': 'Schließen',
    },
    'ja': {'skip': 'スキップ', 'dontShowAgain': '二度と表示しない', 'close': '閉じる'},
    'zh': {'skip': '跳过', 'dontShowAgain': '不再显示', 'close': '关闭'},
    'ko': {'skip': '건너뛰기', 'dontShowAgain': '다시 표시하지 않음', 'close': '닫기'},
    'hi': {
      'skip': 'छोड़ें',
      'dontShowAgain': 'फिर से न दिखाएं',
      'close': 'बंद करें',
    },
    'ar': {
      'skip': 'تخطي',
      'dontShowAgain': 'عدم الإظهار مرة أخرى',
      'close': 'إغلاق',
    },
    'pt': {
      'skip': 'Pular',
      'dontShowAgain': 'Não mostrar novamente',
      'close': 'Fechar',
    },
    'ru': {
      'skip': 'Пропустить',
      'dontShowAgain': 'Больше не показывать',
      'close': 'Закрыть',
    },
    'th': {'skip': 'ข้าม', 'dontShowAgain': 'ไม่ต้องแสดงอีก', 'close': 'ปิด'},
    'vi': {
      'skip': 'Bỏ qua',
      'dontShowAgain': 'Không hiển thị lại',
      'close': 'Đóng',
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
  bool isSupported(Locale locale) => [
    'en',
    'my',
    'es',
    'fr',
    'de',
    'ja',
    'zh',
    'ko',
    'hi',
    'ar',
    'pt',
    'ru',
    'th',
    'vi',
  ].contains(locale.languageCode);

  @override
  Future<PromoLocalizations> load(Locale locale) =>
      SynchronousFuture<PromoLocalizations>(PromoLocalizations(locale));

  @override
  bool shouldReload(PromoLocalizationsDelegate old) => false;
}
