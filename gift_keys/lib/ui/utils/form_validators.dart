import 'package:gift_keys/ui/i18n/translations.g.dart';

final class const FormValidators(
  final Translations$widgets$form$en _translations,
) {
  String? validateAid(String? val) {
    late final validation = _translations.aid.validation;

    return switch (val) {
      null || '' => validation.empty,
      String() when !RegExp(r'^[0-9A-Fa-f]+$').hasMatch(val) => validation.hex,
      String() when val.length < 10 || val.length > 32 || val.length.isOdd =>
        validation.length,
      String() => null,
    };
  }

  String? validateBirthday(DateTime? val) => switch (val) {
    null => _translations.birthday.validation,
    DateTime() => null,
  };

  String? validateName(String? val) => _validateEmpty(
    value: val,
    message: _translations.name.validation,
  );

  String? validatePassword(String? val) {
    late final validation = _translations.password.validation;

    return switch (val) {
      null || '' => validation.empty,
      String() when val.length < 4 || val.length > 32 => validation.length,
      String() => null,
    };
  }

  static String? _validateEmpty({
    required String? value,
    required String message,
  }) => switch (value) {
    null || '' => message,
    String() => null,
  };
}
