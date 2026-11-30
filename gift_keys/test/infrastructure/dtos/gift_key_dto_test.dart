import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart' as domain;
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

    test(
      'throws FormatException when json is invalid.',
      () => expect(
        () => GiftKeyDto.fromJson(const {}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Invalid json structure for GiftKeyDto.',
          ),
        ),
      ),
    );

    test(
      'throws FormatException when a field has the wrong type.',
      () => expect(
        () => GiftKeyDto.fromJson(const {
          'id': 1,
          'name': 'Name',
          'birthday': '2025-01-01',
          'aid': 'F000000001',
          'password': 1234,
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Invalid json structure for GiftKeyDto.',
          ),
        ),
      ),
    );

    test('keeps an invalid birthday out of the error.', () {
      expect(
        () => GiftKeyDto.fromJson(const {
          'id': 1,
          'name': 'Name',
          'birthday': 'secret-date',
          'aid': 'F000000001',
          'password': '1234',
        }),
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
        domain.GiftKey(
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
