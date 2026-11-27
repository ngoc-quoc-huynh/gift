import 'package:equatable/equatable.dart';
import 'package:gift_keys/domain/models/key.dart' as domain;

final class GiftKeyDto extends Equatable {
  const GiftKeyDto({
    required this.id,
    required this.name,
    required this.birthday,
    required this.aid,
    required this.password,
  });

  factory GiftKeyDto.fromJson(Map<String, dynamic> json) => switch (json) {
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
        birthday: DateTime.parse(birthday),
        aid: aid,
        password: password,
      ),
    _ => throw const FormatException('Invalid json structure for GiftKeyDto.'),
  };

  final int id;
  final String name;
  final DateTime birthday;
  final String aid;
  final String password;

  domain.GiftKey toDomain() => domain.GiftKey(
    id: id,
    name: name,
    birthday: birthday,
    aid: aid,
    password: password,
  );

  @override
  List<Object?> get props => [id, name, birthday, aid, password];
}
