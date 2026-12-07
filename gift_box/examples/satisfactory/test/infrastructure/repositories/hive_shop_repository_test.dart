import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/hive_shop_repository.dart';
import 'package:hive_ce/hive.dart';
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

    expect(item, const ShopItem(id: 'ada', price: 2));
  });

  test(
    'loadItem throws ShopItemNotFoundException for an unknown id.',
    () => expect(
      repository.loadItem('unknown'),
      throwsA(isA<ShopItemNotFoundException>()),
    ),
  );

  test(
    'loadAdaAudio throws ShopItemNotFoundException for an unknown id.',
    () => expect(
      repository.loadAdaAudio('unknown'),
      throwsA(isA<ShopItemNotFoundException>()),
    ),
  );

  test('buyItem stores the purchase.', () async {
    when(() => box.put('ada', true)).thenAnswer((_) => Future<void>.value());

    await repository.buyItem('ada');

    verify(() => box.put('ada', true)).called(1);
  });

  test('buyItem throws ShopStorageException and logs.', () async {
    when(
      () => box.put('ada', true),
    ).thenThrow(const FileSystemException('disk full'));

    await expectLater(
      repository.buyItem('ada'),
      throwsA(isA<ShopStorageException>()),
    );
    verify(
      () => logger.logError(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
  });

  test('resetPurchasedItems deletes only the resettable purchases.', () async {
    when(
      () => box.deleteAll(any()),
    ).thenAnswer((_) => Future<void>.value());

    await repository.resetPurchasedItems();

    verify(
      () => box.deleteAll(['dark-mode', 'german-drive', 'reset', 'music-tape']),
    ).called(1);
  });

  test('resetPurchasedItems throws ShopStorageException and logs.', () async {
    when(
      () => box.deleteAll(any()),
    ).thenThrow(const FileSystemException('disk full'));

    await expectLater(
      repository.resetPurchasedItems(),
      throwsA(isA<ShopStorageException>()),
    );
    verify(
      () => logger.logError(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
  });

  test('watchPurchasedItemIds emits now and after every change.', () async {
    final changes = StreamController<BoxEvent>();
    addTearDown(changes.close);
    var purchased = false;
    when(box.watch).thenAnswer((_) => changes.stream);
    when(() => box.containsKey(any<Object?>())).thenAnswer(
      (invocation) =>
          purchased && invocation.positionalArguments.first == 'ada',
    );

    final ids = repository.watchPurchasedItemIds();
    final expectation = expectLater(
      ids,
      emitsInOrder([
        <ShopItemId>{},
        {ShopItemId.ada},
      ]),
    );
    await Future<void>.delayed(.zero);
    purchased = true;
    changes.add(const BoxEvent('ada', true, false));

    await expectation;
  });

  test('watchMetas marks bought items as purchased.', () async {
    when(box.watch).thenAnswer((_) => const Stream.empty());
    when(() => box.get(any<Object?>())).thenReturn(null);
    when(() => box.get('ada')).thenReturn(true);

    final metas = await repository.watchMetas().first;

    expect(
      {for (final meta in metas) meta.id: meta.isPurchased},
      {
        for (final id in ShopItemId.values) id.id: id == ShopItemId.ada,
      },
    );
  });

  test('every Ada audio is a bundled asset.', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final assets = (await AssetManifest.loadFromAssetBundle(
      rootBundle,
    )).listAssets();

    for (final id in ShopItemId.values) {
      final audio = await repository.loadAdaAudio(id.id);
      expect(assets, contains(audio.path));
    }
  });
}
