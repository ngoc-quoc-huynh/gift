import 'package:equatable/equatable.dart';
import 'package:gift_keys/domain/models/gift_key.dart' as domain;

final class const GiftKeyDto({
  required final int id,
  required final String name,
  required final DateTime birthday,
  required final String aid,
  required final String password,
}) extends Equatable {
  factory fromJson(Map<String, dynamic> json) => switch (json) {
    {
      'id': final int id,
      'name': final String name,
      'birthday': final String birthday,
      'aid': final String aid,
      'password': final String password,
    } =>
      GiftKeyDto(
        id: id,
        name: name,
        birthday: _parseBirthday(birthday),
        aid: aid,
        password: password,
      ),
    _ => throw const FormatException('Invalid json structure for GiftKeyDto.'),
  };

  /// Throws without the value, which is user data and would reach the logs.
  static DateTime _parseBirthday(String birthday) =>
      DateTime.tryParse(birthday) ??
      (throw const FormatException('Invalid birthday for GiftKeyDto.'));

  domain.GiftKey toDomain() => domain.GiftKey(
    id: id,
    name: name,
    birthday: birthday,
    aid: aid,
    password: password,
  );

  @override
  List<Object?> get props => [id, name, birthday, aid, password];

  /// Keeps [aid] and [password] out of logs and test output.
  @override
  bool get stringify => false;
}
