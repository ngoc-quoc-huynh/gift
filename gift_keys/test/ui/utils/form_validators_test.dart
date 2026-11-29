import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/utils/form_validators.dart';

void main() {
  final form = t.widgets.form;
  final validators = FormValidators(form);

  group('validateAid', () {
    test('returns the empty message for null or empty input.', () {
      expect(validators.validateAid(null), form.aid.validation.empty);
      expect(validators.validateAid(''), form.aid.validation.empty);
    });

    test(
      'returns the hex message for a non-hex AID.',
      () => expect(validators.validateAid('z'), form.aid.validation.hex),
    );

    test(
      'returns the length message for an AID of invalid length.',
      () => expect(validators.validateAid('0'), form.aid.validation.length),
    );

    test(
      'returns null for a valid AID.',
      () => expect(validators.validateAid('F000000001'), isNull),
    );
  });

  group('validateBirthday', () {
    test(
      'returns the message when no date is set.',
      () => expect(
        validators.validateBirthday(null),
        form.birthday.validation,
      ),
    );

    test(
      'returns null for a date.',
      () => expect(validators.validateBirthday(DateTime(2025)), isNull),
    );
  });

  group('validateName', () {
    test('returns the message for a missing or blank name.', () {
      expect(validators.validateName(null), form.name.validation);
      expect(validators.validateName('  '), form.name.validation);
    });

    test(
      'returns null for a name.',
      () => expect(validators.validateName('Name'), isNull),
    );
  });

  group('validatePassword', () {
    test('returns the empty message for null or empty input.', () {
      expect(
        validators.validatePassword(null),
        form.password.validation.empty,
      );
      expect(validators.validatePassword(''), form.password.validation.empty);
    });

    test(
      'returns the short message for a PIN under 4 characters.',
      () => expect(
        validators.validatePassword('123'),
        form.password.validation.short,
      ),
    );

    test(
      'returns the long message for a PIN over 127 bytes.',
      () => expect(
        validators.validatePassword('0' * 128),
        form.password.validation.long,
      ),
    );

    test(
      'returns null for a valid PIN.',
      () => expect(validators.validatePassword('1234'), isNull),
    );
  });
}
