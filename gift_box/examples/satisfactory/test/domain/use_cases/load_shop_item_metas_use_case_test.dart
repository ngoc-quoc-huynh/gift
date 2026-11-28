import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_shop_item_metas_use_case.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the metas.', () async {
    final shopRepository = MockShopRepository();
    const metas = [
      ShopItemMeta(
        id: 'ada',
        price: 2,
        asset: Asset.ada,
        height: 50,
        isPurchased: false,
      ),
    ];
    when(shopRepository.loadMetas).thenAnswer((_) async => metas);

    expect(await LoadShopItemMetasUseCase(shopRepository)(), metas);
  });
}
