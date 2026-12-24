import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/infrastructure/dtos/gift_key_meta_dto.dart';

void main() {
  const json = {'id': 1, 'name': 'Name', 'birthday': '2025-01-01'};
  final dto = GiftKeyMetaDto(id: 1, name: 'Name', birthday: DateTime(2025));

  group('fromJson', () {
    test(
      'parses a valid json map.',
      () => expect(GiftKeyMetaDto.fromJson(json), dto),
    );

    test('rejects missing fields.', () {
      expect(() => GiftKeyMetaDto.fromJson(const {}), throwsFormatException);
    });

    test('rejects a field with the wrong type.', () {
      final invalid = {...json, 'id': '1'};
      expect(
        () => GiftKeyMetaDto.fromJson(invalid),
        throwsFormatException,
      );
    });

    test('keeps an invalid birthday out of the error.', () {
      final invalid = {...json, 'birthday': 'secret-date'};
      expect(
        () => GiftKeyMetaDto.fromJson(invalid),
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
        GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime(2025)),
      ),
    );
  });

  group('toString', () {
    test('hides the name and birthday.', () {
      final dto = GiftKeyMetaDto(
        id: 1,
        name: 'Secret',
        birthday: DateTime(1999),
      );

      expect(dto.toString(), isNot(contains('Secret')));
      expect(dto.toString(), isNot(contains('1999')));
    });
  });
}
