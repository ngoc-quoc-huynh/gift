import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_shop_item_use_case.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the item.', () async {
    final shopRepository = MockShopRepository();
    const item = ShopItem(id: 'ada', price: 2, asset: Asset.ada, height: 100);
    when(() => shopRepository.loadItem('ada')).thenAnswer((_) async => item);

    expect(await LoadShopItemUseCase(shopRepository)('ada'), item);
  });
}
