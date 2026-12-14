import 'dart:io';

import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';
import 'package:hive_ce/hive.dart';

final class const HiveShopRepository(
  final Box<bool> _box,
  final LoggerRepository _loggerRepository,
) implements ShopRepository {
  @override
  Stream<Set<ShopItem>> watchPurchasedItems() => Stream.multi(
    (controller) {
      final subscription = _box.watch().listen(
        (_) => controller.add(_loadPurchasedItems()),
      );
      controller
        ..add(_loadPurchasedItems())
        ..onCancel = subscription.cancel;
    },
  );

  @override
  Future<void> buyItem(ShopItem item) async {
    try {
      await _box.put(item.id, true);
      _loggerRepository.logInfo('Bought shop item: ${item.id}');
    } on FileSystemException catch (e, stackTrace) {
      _fail(
        'Failed to buy shop item: ${item.id}',
        e,
        stackTrace,
      );
    }
  }

  @override
  Future<AdaAudio> loadAdaAudio(ShopItem item) async => _audios[item]!;

  @override
  Future<Set<ShopItem>> loadPurchasedItems() async => _loadPurchasedItems();

  @override
  Future<void> removePurchases(Iterable<ShopItem> items) async {
    try {
      await _box.deleteAll(items.map((item) => item.id));
      _loggerRepository.logInfo('Removed purchased shop items.');
    } on FileSystemException catch (e, stackTrace) {
      _fail(
        'Failed to remove purchased shop items.',
        e,
        stackTrace,
      );
    }
  }

  Set<ShopItem> _loadPurchasedItems() => {
    for (final item in ShopItem.values)
      if (_box.get(item.id) ?? false) item,
  };

  Never _fail(String message, Exception e, StackTrace stackTrace) {
    _loggerRepository.logError(
      message,
      error: e,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(
      const ShopStorageException(),
      stackTrace,
    );
  }

  static const _adaAudioPath = 'assets/audios/ada';

  static const _audios = <ShopItem, AdaAudio>{
    ShopItem.ada: AdaAudio(
      '$_adaAudioPath/ada.mp3',
      [
        .zero,
        Duration(milliseconds: 6000),
      ],
    ),
    ShopItem.darkMode: AdaAudio(
      '$_adaAudioPath/dark_mode.mp3',
      [
        .zero,
        Duration(milliseconds: 7000),
      ],
    ),
    ShopItem.germanDrive: AdaAudio(
      '$_adaAudioPath/german_drive.mp3',
      [
        .zero,
        Duration(milliseconds: 7600),
      ],
    ),
    ShopItem.coffeeCup: AdaAudio(
      '$_adaAudioPath/coffee_cup.mp3',
      [
        .zero,
        Duration(milliseconds: 5500),
        Duration(milliseconds: 11000),
      ],
    ),
    ShopItem.reset: AdaAudio(
      '$_adaAudioPath/reset.mp3',
      [
        .zero,
        Duration(milliseconds: 6500),
      ],
    ),
    ShopItem.musicTape: AdaAudio(
      '$_adaAudioPath/music_tape.mp3',
      [
        .zero,
        Duration(milliseconds: 6500),
      ],
    ),
  };
}
