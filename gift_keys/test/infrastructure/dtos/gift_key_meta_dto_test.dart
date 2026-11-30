import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart' as domain;
import 'package:gift_keys/infrastructure/dtos/gift_key_meta_dto.dart';

void main() {
  const json = {'id': 1, 'name': 'Name', 'birthday': '2025-01-01'};
  final dto = GiftKeyMetaDto(id: 1, name: 'Name', birthday: DateTime(2025));

  group('fromJson', () {
    test(
      'parses a valid json map.',
      () => expect(GiftKeyMetaDto.fromJson(json), dto),
    );

    test(
      'throws FormatException when json is invalid.',
      () => expect(
        () => GiftKeyMetaDto.fromJson(const {}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Invalid json structure for GiftKeyMetaDto.',
          ),
        ),
      ),
    );

    test(
      'throws FormatException when a field has the wrong type.',
      () => expect(
        () => GiftKeyMetaDto.fromJson(const {
          'id': '1',
          'name': 'Name',
          'birthday': '2025-01-01',
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Invalid json structure for GiftKeyMetaDto.',
          ),
        ),
      ),
    );

    test('keeps an invalid birthday out of the error.', () {
      expect(
        () => GiftKeyMetaDto.fromJson(const {
          'id': 1,
          'name': 'Name',
          'birthday': 'secret-date',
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
        domain.GiftKeyMeta(id: 1, name: 'Name', birthday: DateTime(2025)),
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
