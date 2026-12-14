import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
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

  test('buyItem stores the purchase.', () async {
    when(() => box.put('ada', true)).thenAnswer((_) => Future<void>.value());

    await repository.buyItem(ShopItem.ada);

    verify(() => box.put('ada', true)).called(1);
    verify(() => logger.logInfo('Bought shop item: ada')).called(1);
  });

  test('buyItem throws ShopStorageException and logs.', () async {
    when(
      () => box.put('ada', true),
    ).thenThrow(const FileSystemException('disk full'));

    await expectLater(
      repository.buyItem(ShopItem.ada),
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

  test('removePurchases deletes the given purchases.', () async {
    when(
      () => box.deleteAll(any()),
    ).thenAnswer((_) => Future<void>.value());

    await repository.removePurchases([ShopItem.darkMode, ShopItem.reset]);

    verify(
      () => box.deleteAll(['dark-mode', 'reset']),
    ).called(1);
  });

  test('removePurchases throws ShopStorageException and logs.', () async {
    when(
      () => box.deleteAll(any()),
    ).thenThrow(const FileSystemException('disk full'));

    await expectLater(
      repository.removePurchases([ShopItem.darkMode, ShopItem.reset]),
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

  test('watchPurchasedItems emits now and after every change.', () async {
    final changes = StreamController<BoxEvent>();
    addTearDown(changes.close);
    var purchased = false;
    when(box.watch).thenAnswer((_) => changes.stream);
    when(() => box.get(any<Object?>())).thenAnswer(
      (invocation) =>
          purchased && invocation.positionalArguments.first == 'ada',
    );

    final items = repository.watchPurchasedItems();
    final expectation = expectLater(
      items,
      emitsInOrder([
        <ShopItem>{},
        {ShopItem.ada},
      ]),
    );
    await Future<void>.delayed(.zero);
    purchased = true;
    changes.add(const BoxEvent('ada', true, false));

    await expectation;
  });

  test('every Ada audio is a bundled asset.', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final assets = (await AssetManifest.loadFromAssetBundle(
      rootBundle,
    )).listAssets();

    for (final item in ShopItem.values) {
      final audio = await repository.loadAdaAudio(item);
      expect(assets, contains(audio.path));
    }
  });
}
