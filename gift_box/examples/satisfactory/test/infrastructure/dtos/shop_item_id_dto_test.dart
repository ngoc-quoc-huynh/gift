import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/infrastructure/dtos/shop_item_id_dto.dart';

void main() {
  test('byId returns the matching dto.', () {
    for (final dto in ShopItemIdDto.values) {
      expect(ShopItemIdDto.byId(dto.id), dto);
    }
  });

  test(
    'byId throws FormatException for an unknown id.',
    () => expect(() => ShopItemIdDto.byId('unknown'), throwsFormatException),
  );

  test('toDomain keeps the id.', () {
    for (final dto in ShopItemIdDto.values) {
      expect(dto.toDomain().id, dto.id);
    }
    expect(ShopItemIdDto.musicTape.toDomain(), ShopItemId.musicTape);
  });
}
