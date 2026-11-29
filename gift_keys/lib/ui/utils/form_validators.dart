import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';

final class const FormValidators(
  final Translations$widgets$form$en _translations,
) {
  String? validateAid(String? val) {
    final validation = _translations.aid.validation;

    return switch (val) {
      null || '' => validation.empty,
      String() when !GiftKey.isHexAid(val) => validation.hex,
      String() when !GiftKey.hasValidAidLength(val) => validation.length,
      String() => null,
    };
  }

  String? validateBirthday(DateTime? val) => switch (val) {
    null => _translations.birthday.validation,
    DateTime() => null,
  };

  String? validateName(String? val) => switch (val?.trim()) {
    null || '' => _translations.name.validation,
    String() => null,
  };

  String? validatePassword(String? val) {
    final validation = _translations.password.validation;

    return switch (val) {
      null || '' => validation.empty,
      String() when GiftKey.isPasswordTooShort(val) => validation.short,
      String() when GiftKey.isPasswordTooLong(val) => validation.long,
      String() => null,
    };
  }
}
