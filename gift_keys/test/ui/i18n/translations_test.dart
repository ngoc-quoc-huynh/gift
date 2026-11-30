import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('supports every locale in the material localizations.', () {
    for (final locale in AppLocale.values) {
      expect(kMaterialSupportedLanguages, contains(locale.languageCode));
    }
  });
}
