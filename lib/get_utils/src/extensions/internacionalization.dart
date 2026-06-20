import 'dart:ui';

import '../../../get_core/get_core.dart';

class _IntlHost {
  Locale? locale;

  Locale? fallbackLocale;

  Map<String, Map<String, String>> translations = {};
}

extension FirstWhereExt<T> on List<T> {
  /// The first element satisfying [test], or `null` if there are none.
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

extension LocalesIntl on GetInterface {
  static final _intlHost = _IntlHost();

  Locale? get locale => _intlHost.locale;

  Locale? get fallbackLocale => _intlHost.fallbackLocale;

  set locale(Locale? newLocale) => _intlHost.locale = newLocale;

  set fallbackLocale(Locale? newLocale) => _intlHost.fallbackLocale = newLocale;

  Map<String, Map<String, String>> get translations => _intlHost.translations;

  void addTranslations(Map<String, Map<String, String>> tr) {
    translations.addAll(tr);
  }

  void clearTranslations() {
    translations.clear();
  }

  void appendTranslations(Map<String, Map<String, String>> tr) {
    tr.forEach((key, map) {
      if (translations.containsKey(key)) {
        translations[key]!.addAll(map);
      } else {
        translations[key] = map;
      }
    });
  }
}

extension Trans on String {
  /// 优先匹配：
  /// zh_Hans
  /// zh_Hant
  /// zh_CN
  /// zh_TW
  bool get _fullLocaleAndKey {
    final locale = Get.locale;
    if (locale == null) return false;

    final localeKeys = <String>[
      if (locale.scriptCode?.isNotEmpty == true)
        '${locale.languageCode}_${locale.scriptCode}',
      if (locale.countryCode?.isNotEmpty == true)
        '${locale.languageCode}_${locale.countryCode}',
    ];

    for (final key in localeKeys) {
      if (Get.translations.containsKey(key) &&
          Get.translations[key]!.containsKey(this)) {
        return true;
      }
    }

    return false;
  }

  /// 获取当前语言对应的翻译表
  Map<String, String>? get _getSimilarLanguageTranslation {
    final locale = Get.locale;
    if (locale == null) return null;

    // 优先 scriptCode
    if (locale.scriptCode?.isNotEmpty == true) {
      final scriptKey =
          '${locale.languageCode}_${locale.scriptCode}';

      if (Get.translations.containsKey(scriptKey)) {
        return Get.translations[scriptKey];
      }
    }

    // 再 countryCode
    if (locale.countryCode?.isNotEmpty == true) {
      final countryKey =
          '${locale.languageCode}_${locale.countryCode}';

      if (Get.translations.containsKey(countryKey)) {
        return Get.translations[countryKey];
      }
    }

    // 最后 languageCode
    if (Get.translations.containsKey(locale.languageCode)) {
      return Get.translations[locale.languageCode];
    }

    return null;
  }

  String get tr {
    if (Get.locale?.languageCode == null) return this;

    final locale = Get.locale!;

    // 1. scriptCode 优先
    if (locale.scriptCode?.isNotEmpty == true) {
      final scriptKey =
          '${locale.languageCode}_${locale.scriptCode}';

      if (Get.translations.containsKey(scriptKey) &&
          Get.translations[scriptKey]!.containsKey(this)) {
        return Get.translations[scriptKey]![this]!;
      }
    }

    // 2. countryCode
    if (locale.countryCode?.isNotEmpty == true) {
      final countryKey =
          '${locale.languageCode}_${locale.countryCode}';

      if (Get.translations.containsKey(countryKey) &&
          Get.translations[countryKey]!.containsKey(this)) {
        return Get.translations[countryKey]![this]!;
      }
    }

    // 3. languageCode
    final similarTranslation = _getSimilarLanguageTranslation;
    if (similarTranslation != null &&
        similarTranslation.containsKey(this)) {
      return similarTranslation[this]!;
    }

    // 4. fallback
    if (Get.fallbackLocale != null) {
      final fallback = Get.fallbackLocale!;

      final fallbackKeys = <String>[
        if (fallback.scriptCode?.isNotEmpty == true)
          '${fallback.languageCode}_${fallback.scriptCode}',

        if (fallback.countryCode?.isNotEmpty == true)
          '${fallback.languageCode}_${fallback.countryCode}',

        fallback.languageCode,
      ];

      for (final key in fallbackKeys) {
        if (Get.translations.containsKey(key) &&
            Get.translations[key]!.containsKey(this)) {
          return Get.translations[key]![this]!;
        }
      }
    }

    return this;
  }

  String trArgs([List<String> args = const []]) {
    var key = tr;

    if (args.isNotEmpty) {
      for (final arg in args) {
        key = key.replaceFirst(RegExp(r'%s'), arg.toString());
      }
    }

    return key;
  }

  String trPlural(
      [String? pluralKey, int? i, List<String> args = const []]) {
    return i == 1 ? trArgs(args) : pluralKey!.trArgs(args);
  }

  String trParams([Map<String, String> params = const {}]) {
    var trans = tr;

    if (params.isNotEmpty) {
      params.forEach((key, value) {
        trans = trans.replaceAll('@$key', value);
      });
    }

    return trans;
  }

  String trPluralParams(
      [String? pluralKey,
      int? i,
      Map<String, String> params = const {}]) {
    return i == 1 ? trParams(params) : pluralKey!.trParams(params);
  }
}
