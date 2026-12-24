import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/infrastructure/dtos/gift_key_dto.dart';

void main() {
  const json = {
    'id': 1,
    'name': 'Name',
    'birthday': '2025-01-01',
    'aid': 'F000000001',
    'password': '1234',
  };
  final dto = GiftKeyDto(
    id: 1,
    name: 'Name',
    birthday: DateTime(2025),
    aid: 'F000000001',
    password: '1234',
  );

  group('fromJson', () {
    test(
      'parses a valid json map.',
      () => expect(GiftKeyDto.fromJson(json), dto),
    );

    test('rejects missing fields.', () {
      expect(() => GiftKeyDto.fromJson(const {}), throwsFormatException);
    });

    test('rejects a field with the wrong type.', () {
      final invalid = {...json, 'password': 1234};
      expect(
        () => GiftKeyDto.fromJson(invalid),
        throwsFormatException,
      );
    });

    test('keeps an invalid birthday out of the error.', () {
      final invalid = {...json, 'birthday': 'secret-date'};
      expect(
        () => GiftKeyDto.fromJson(invalid),
        throwsA(
          isA<FormatException>()
              .having(
                (e) => e.toString(),
                'toString',
                isNot(contains('secret')),
              )
              .having((e) => e.source, 'source', isNull),
        ),
      );
    });
  });

  group('toDomain', () {
    test(
      'keeps every field.',
      () => expect(
        dto.toDomain(),
        GiftKey(
          id: 1,
          name: 'Name',
          birthday: DateTime(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ),
    );
  });

  group('toString', () {
    test('hides the aid and password.', () {
      final dto = GiftKeyDto(
        id: 1,
        name: 'A',
        birthday: DateTime(2025),
        aid: 'F0010203040506',
        password: 'secret',
      );

      expect(dto.toString(), isNot(contains('F0010203040506')));
      expect(dto.toString(), isNot(contains('secret')));
    });
  });
}
