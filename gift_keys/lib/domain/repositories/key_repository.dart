import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';

abstract interface class KeyRepository {
  Stream<List<GiftKeyMeta>> watchKeyMetas();

  Future<GiftKey> loadKey(int id);

  Future<GiftKeyMeta> saveKey({
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  });

  Future<GiftKeyMeta> updateKey(GiftKey key);

  Future<void> deleteKey(int id);

  Future<void> deleteAllKeys();
}
