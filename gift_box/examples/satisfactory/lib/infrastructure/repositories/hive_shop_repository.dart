import 'dart:io';

import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/exceptions/shop_exception.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/dtos/shop_item_dto.dart';
import 'package:gift_box_satisfactory/infrastructure/dtos/shop_item_id_dto.dart';
import 'package:hive_ce/hive.dart';

final class HiveShopRepository implements ShopRepository {
  const HiveShopRepository(this._box, this._loggerRepository);

  final Box<bool> _box;
  final LoggerRepository _loggerRepository;

  @override
  Stream<List<ShopItemMeta>> watchMetas() => _watch(_loadMetas);

  @override
  Stream<Set<ShopItemId>> watchPurchasedItemIds() =>
      _watch(_loadPurchasedItemIds);

  @override
  Future<ShopItem> loadItem(String id) async => _loadDto(id).toItem();

  @override
  Future<void> buyItem(String id) async {
    try {
      await _box.put(id, true);
      _loggerRepository.logInfo('Bought shop item: $id');
    } on FileSystemException catch (e, stackTrace) {
      _fail('Failed to buy shop item: $id', e, stackTrace);
    }
  }

  @override
  Future<AdaAudio> loadAdaAudio(String id) async => _loadDto(id).audio;

  @override
  Future<Set<ShopItemId>> loadPurchasedItemIds() async =>
      _loadPurchasedItemIds();

  @override
  Future<void> resetPurchasedItems() async {
    try {
      await _box.deleteAll([
        ShopItemIdDto.darkMode.id,
        ShopItemIdDto.germanDrive.id,
        ShopItemIdDto.reset.id,
        ShopItemIdDto.musicTape.id,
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

  List<ShopItemMeta> _loadMetas() => ShopItemIdDto.values
      .map(
        (id) => _rawItems[id]!.toMeta(isPurchased: _loadIsItemPurchased(id)),
      )
      .toList(growable: false);

  Set<ShopItemId> _loadPurchasedItemIds() => {
    for (final item in _rawItems.values)
      if (_box.containsKey(item.id)) ShopItemIdDto.byId(item.id).toDomain(),
  };

  ShopItemDto _loadDto(String id) {
    try {
      return _rawItems[ShopItemIdDto.byId(id)]!;
    } on FormatException catch (e, stackTrace) {
      _loggerRepository.logException(
        'Unknown shop item: $id',
        exception: e,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(const ShopItemNotFoundException(), stackTrace);
    }
  }

  Never _fail(String message, Exception e, StackTrace stackTrace) {
    _loggerRepository.logException(
      message,
      exception: e,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(const ShopStorageException(), stackTrace);
  }

  static const _adaAudioPath = 'assets/audios/ada';

  static final _rawItems = <ShopItemIdDto, ShopItemDto>{
    ShopItemIdDto.ada: ShopItemDto(
      id: ShopItemIdDto.ada.id,
      price: 2,
      audio: const AdaAudio(
        '$_adaAudioPath/ada.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6000)),
        ],
      ),
    ),
    ShopItemIdDto.coffeeCup: ShopItemDto(
      id: ShopItemIdDto.coffeeCup.id,
      price: 1,
      audio: const AdaAudio(
        '$_adaAudioPath/coffee_cup.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 5500)),
          TranscriptSegment(Duration(milliseconds: 11000)),
        ],
      ),
    ),
    ShopItemIdDto.darkMode: ShopItemDto(
      id: ShopItemIdDto.darkMode.id,
      price: 1,
      audio: const AdaAudio(
        '$_adaAudioPath/dark_mode.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 7000)),
        ],
      ),
    ),
    ShopItemIdDto.germanDrive: ShopItemDto(
      id: ShopItemIdDto.germanDrive.id,
      price: 1,
      audio: const AdaAudio(
        '$_adaAudioPath/german_drive.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 7600)),
        ],
      ),
    ),

    ShopItemIdDto.reset: ShopItemDto(
      id: ShopItemIdDto.reset.id,
      price: 3,
      audio: const AdaAudio(
        '$_adaAudioPath/reset.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6500)),
        ],
      ),
    ),
    ShopItemIdDto.musicTape: ShopItemDto(
      id: ShopItemIdDto.musicTape.id,
      price: 2,
      audio: const AdaAudio(
        '$_adaAudioPath/music_tape.mp3',
        [
          TranscriptSegment(),
          TranscriptSegment(Duration(milliseconds: 6500)),
        ],
      ),
    ),
  };

  bool _loadIsItemPurchased(ShopItemIdDto key) => _box.get(key.id) ?? false;
}
