import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/hive_shop_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final box = MockBox<bool>();
  final logger = MockLoggerRepository();
  final repository = HiveShopRepository(box, logger);

  setUpAll(() {
    registerFallbackValue(const FormatException());
    registerFallbackValue(StackTrace.empty);
    registerFallbackValue(<String>[]);
  });

  tearDown(() {
    reset(box);
    reset(logger);
  });

  test('loadItem returns the item.', () async {
    final item = await repository.loadItem(ShopItemId.ada.id);

    expect(item.id, ShopItemId.ada.id);
  });

  test(
    'loadItem throws ShopItemNotFoundException for an unknown id.',
    () => expect(
      () => repository.loadItem('unknown'),
      throwsA(isA<ShopItemNotFoundException>()),
    ),
  );

  test(
    'loadAdaAudio throws ShopItemNotFoundException for an unknown id.',
    () => expect(
      () => repository.loadAdaAudio('unknown'),
      throwsA(isA<ShopItemNotFoundException>()),
    ),
  );

  test('buyItem throws ShopStorageException and logs.', () async {
    when(
      () => box.put('ada', true),
    ).thenThrow(const FileSystemException('disk full'));

    await expectLater(
      repository.buyItem('ada'),
      throwsA(isA<ShopStorageException>()),
    );
    verify(
      () => logger.logException(
        any(),
        exception: any(named: 'exception'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
  });

  test('resetPurchasedItems throws ShopStorageException.', () async {
    when(
      () => box.deleteAll(any()),
    ).thenThrow(const FileSystemException('disk full'));

    await expectLater(
      repository.resetPurchasedItems(),
      throwsA(isA<ShopStorageException>()),
    );
  });
}
