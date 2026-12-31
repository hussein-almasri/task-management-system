import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Reads an ARB file as a plain JSON map (message keys plus @@ metadata).
Map<String, dynamic> _readArb(String fileName) {
  final file = File('lib/l10n/$fileName');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

void main() {
  group('Localization coverage', () {
    late Map<String, dynamic> en;
    late Map<String, dynamic> ar;

    setUp(() {
      en = _readArb('app_en.arb');
      ar = _readArb('app_ar.arb');
    });

    test('Every English message key exists in Arabic and vice versa', () {
      final enKeys = en.keys.where((k) => !k.startsWith('@@')).toSet();
      final arKeys = ar.keys.where((k) => !k.startsWith('@@')).toSet();

      expect(arKeys, containsAll(enKeys));
      expect(enKeys, containsAll(arKeys));
    });

    test('Every Arabic message value is non-empty and non-null', () {
      for (final key in ar.keys) {
        if (key.startsWith('@@')) continue;
        final value = ar[key] as String?;
        expect(value, isNotNull, reason: 'Arabic value for $key is null');
        expect(value, isNotEmpty, reason: 'Arabic value for $key is empty');
      }
    });

    test('Arabic values are not plain untranslated English words', () {
      final untranslated = <String>[];
      final englishOnly = RegExp(r'^[A-Za-z]{4,}$');
      // Language-name keys are intentionally left in English so users can
      // recognize the language they are switching to/from.
      final languageNames = {'english', 'arabic', 'language'};
      // Brand keys are intentionally identical in every locale: the product
      // name is a proper noun and is never translated.
      final brandNames = {'appTitle'};
      for (final key in en.keys) {
        if (key.startsWith('@@')) continue;
        if (languageNames.contains(key)) continue;
        if (brandNames.contains(key)) continue;
        final enVal = en[key] as String?;
        final arVal = ar[key] as String?;
        if (enVal == null || arVal == null) continue;
        if (englishOnly.hasMatch(arVal) && arVal == enVal) {
          untranslated.add('$key (EN="$enVal" AR="$arVal")');
        }
      }
      expect(
        untranslated,
        isEmpty,
        reason:
            'Likely untranslated Arabic values: ${untranslated.join(', ')}',
      );
    });
  });

  group('Language switching', () {
    test('Both locale catalogs load and contain shared keys', () {
      final enCatalog = _readArb('app_en.arb');
      final arCatalog = _readArb('app_ar.arb');
      expect(enCatalog.containsKey('retry'), isTrue);
      expect(arCatalog.containsKey('retry'), isTrue);
    });

    test('Arabic and English retry translations differ', () {
      final enVal = _readArb('app_en.arb')['retry'] as String;
      final arVal = _readArb('app_ar.arb')['retry'] as String;
      expect(enVal, 'Retry');
      expect(arVal, isNot('Retry'));
    });
  });
}
