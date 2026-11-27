import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/key.dart' as domain;
import 'package:gift_keys/infrastructure/dtos/gift_key_dto.dart';

void main() {
  group('fromJson', () {
    test(
      'returns correctly.',
      () => expect(
        GiftKeyDto.fromJson(const {
          'id': 1,
          'name': 'Name',
          'birthday': '2025-01-01',
          'aid': 'F000000001',
          'password': '1234',
        }),
        GiftKeyDto(
          id: 1,
          name: 'Name',
          birthday: DateTime(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ),
    );

    test(
      'throws FormatException if json is invalid.',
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
  });

  group('toDomain', () {
    test(
      'returns correctly.',
      () => expect(
        GiftKeyDto(
          id: 1,
          name: 'Name',
          birthday: DateTime(2025),
          aid: 'F000000001',
          password: '1234',
        ).toDomain(),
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
}
