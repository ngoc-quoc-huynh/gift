import 'dart:io';

import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';
import 'package:hive_ce/hive.dart';

final class const HiveShopRepository(
  final Box<bool> _box,
  final LoggerRepository _loggerRepository,
) implements ShopRepository {
  @override
  Stream<List<ShopItemMeta>> watchMetas() => _watch(_loadMetas);

  @override
  Stream<Set<ShopItemId>> watchPurchasedItemIds() =>
      _watch(_loadPurchasedItemIds);

  @override
  Future<ShopItem> loadItem(ShopItemId id) async =>
      ShopItem(id: id, price: _items[id]!.price);

  @override
  Future<void> buyItem(ShopItemId id) async {
    try {
      await _box.put(id.id, true);
      _loggerRepository.logInfo('Bought shop item: ${id.id}');
    } on FileSystemException catch (e, stackTrace) {
      _fail('Failed to buy shop item: ${id.id}', e, stackTrace);
    }
  }

  @override
  Future<AdaAudio> loadAdaAudio(ShopItemId id) async => _items[id]!.audio;

  @override
  Future<Set<ShopItemId>> loadPurchasedItemIds() async =>
      _loadPurchasedItemIds();

  @override
  Future<void> resetPurchasedItems() async {
    try {
      await _box.deleteAll([
        ShopItemId.darkMode.id,
        ShopItemId.germanDrive.id,
        ShopItemId.reset.id,
        ShopItemId.musicTape.id,
      ]);
      _loggerRepository.logInfo('Reset purchased shop items.');
    } on FileSystemException catch (e, stackTrace) {
      _fail('Failed to reset purchased shop items.', e, stackTrace);
    }
  }

  /// Subscribes to changes first, so no change between both is missed.
  Stream<T> _watch<T>(T Function() load) => Stream.multi((controller) {
    final subscription = _box.watch().listen(
      (_) => controller.add(load()),
      onError: controller.addError,
    );
    controller
      ..add(load())
      ..onCancel = subscription.cancel;
  });

  List<ShopItemMeta> _loadMetas() => [
    for (final MapEntry(key: id, value: item) in _items.entries)
      ShopItemMeta(
        id: id,
        price: item.price,
        isPurchased: _isPurchased(id),
      ),
  ];

  Set<ShopItemId> _loadPurchasedItemIds() => {
    for (final id in ShopItemId.values)
      if (_isPurchased(id)) id,
  };

  bool _isPurchased(ShopItemId id) => _box.get(id.id) ?? false;

  Never _fail(String message, Exception e, StackTrace stackTrace) {
    _loggerRepository.logError(
      message,
      error: e,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(const ShopStorageException(), stackTrace);
  }

  static const _adaAudioPath = 'assets/audios/ada';

  static const _items = <ShopItemId, ({int price, AdaAudio audio})>{
    ShopItemId.ada: (
      price: 2,
      audio: AdaAudio(
        '$_adaAudioPath/ada.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6000)),
        ],
      ),
    ),
    ShopItemId.darkMode: (
      price: 1,
      audio: AdaAudio(
        '$_adaAudioPath/dark_mode.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 7000)),
        ],
      ),
    ),
    ShopItemId.germanDrive: (
      price: 1,
      audio: AdaAudio(
        '$_adaAudioPath/german_drive.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 7600)),
        ],
      ),
    ),
    ShopItemId.coffeeCup: (
      price: 1,
      audio: AdaAudio(
        '$_adaAudioPath/coffee_cup.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 5500)),
          TranscriptSegment(Duration(milliseconds: 11000)),
        ],
      ),
    ),
    ShopItemId.reset: (
      price: 3,
      audio: AdaAudio(
        '$_adaAudioPath/reset.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6500)),
        ],
      ),
    ),
    ShopItemId.musicTape: (
      price: 2,
      audio: AdaAudio(
        '$_adaAudioPath/music_tape.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6500)),
        ],
      ),
    ),
  };
}
