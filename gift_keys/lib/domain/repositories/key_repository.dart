import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';

abstract interface class KeyRepository {
  Future<GiftKeyMeta> saveKey({
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  });

  Stream<List<GiftKeyMeta>> watchKeyMetas();

  Future<GiftKey> loadKey(int id);

  Future<void> deleteKeys();

  Future<void> deleteKey(int id);

  Future<GiftKeyMeta> updateKey({
    required int id,
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  });
}
