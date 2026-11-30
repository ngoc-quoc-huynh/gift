import 'package:equatable/equatable.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart' as domain;

final class const GiftKeyMetaDto({
  required final int id,
  required final String name,
  required final DateTime birthday,
}) extends Equatable {
  factory fromJson(Map<String, dynamic> json) => switch (json) {
    {
      'id': final int id,
      'name': final String name,
      'birthday': final String birthday,
    } =>
      GiftKeyMetaDto(
        id: id,
        name: name,
        birthday: _parseBirthday(birthday),
      ),
    _ => throw const FormatException(
      'Invalid json structure for GiftKeyMetaDto.',
    ),
  };

  /// Throws without the value, which is user data and would reach the logs.
  static DateTime _parseBirthday(String birthday) =>
      DateTime.tryParse(birthday) ??
      (throw const FormatException('Invalid birthday for GiftKeyMetaDto.'));

  domain.GiftKeyMeta toDomain() =>
      domain.GiftKeyMeta(id: id, name: name, birthday: birthday);

  @override
  List<Object?> get props => [id, name, birthday];

  /// Keeps [name] and [birthday] out of logs and test output.
  @override
  bool get stringify => false;
}
