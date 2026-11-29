import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/utils/form_validators.dart';

void main() {
  final translations = AppLocale.en.buildSync();
  final formTranslations = translations.widgets.form;
  final validators = FormValidators(formTranslations);

  group('validateAid', () {
    test('returns validation empty correctly.', () {
      expect(
        validators.validateAid(null),
        formTranslations.aid.validation.empty,
      );
      expect(
        validators.validateAid(''),
        formTranslations.aid.validation.empty,
      );
    });

    test(
      'returns validation hex correctly.',
      () => expect(
        validators.validateAid('z'),
        formTranslations.aid.validation.hex,
      ),
    );

    test('returns validation length correctly.', () {
      expect(
        validators.validateAid('0'),
        formTranslations.aid.validation.length,
      );
      expect(
        validators.validateAid('0' * 33),
        formTranslations.aid.validation.length,
      );
      expect(
        validators.validateAid('0' * 11),
        formTranslations.aid.validation.length,
      );
    });

    test('returns null correctly.', () {
      expect(validators.validateAid('0123456789' * 2), isNull);
      expect(validators.validateAid('abcdef' * 2), isNull);
      expect(validators.validateAid('ABCDEF' * 2), isNull);
      expect(validators.validateAid('0123456789abcdef'), isNull);
      expect(validators.validateAid('0123456789ABCDEF'), isNull);
    });
  });

  group('validateBirthday', () {
    test(
      'returns validation empty correctly.',
      () => expect(
        validators.validateBirthday(null),
        formTranslations.birthday.validation,
      ),
    );

    test(
      'returns null correctly.',
      () => expect(validators.validateBirthday(DateTime(2025)), isNull),
    );
  });

  group('validateName', () {
    test('returns validation empty correctly.', () {
      expect(
        validators.validateName(null),
        formTranslations.name.validation,
      );
      expect(validators.validateName(''), formTranslations.name.validation);
      expect(validators.validateName('  '), formTranslations.name.validation);
    });

    test(
      'returns null correctly.',
      () => expect(validators.validateName('Name'), isNull),
    );
  });

  group('validatePassword', () {
    test('returns validation empty correctly.', () {
      expect(
        validators.validatePassword(null),
        formTranslations.password.validation.empty,
      );
      expect(
        validators.validatePassword(''),
        formTranslations.password.validation.empty,
      );
    });

    test('returns validation length correctly.', () {
      expect(
        validators.validatePassword('123'),
        formTranslations.password.validation.length,
      );
      expect(
        validators.validatePassword('0' * 33),
        formTranslations.password.validation.length,
      );
    });

    test('returns null correctly.', () {
      expect(validators.validatePassword('1234'), isNull);
      expect(validators.validatePassword('0' * 32), isNull);
    });
  });
}
