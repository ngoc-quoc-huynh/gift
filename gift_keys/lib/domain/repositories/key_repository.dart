import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';

/// Methods throw [KeyStorageException] if the storage fails.
abstract interface class KeyRepository {
  /// Emits all key metas, again after every change.
  Stream<List<GiftKeyMeta>> watchKeyMetas();

  /// Throws [KeyNotFoundException] if no key has [id].
  Future<GiftKey> loadKey(int id);

  /// Returns the meta of the new key.
  Future<GiftKeyMeta> saveKey({
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  });

  /// Throws [KeyNotFoundException] if no key has the id of [key].
  Future<GiftKeyMeta> updateKey(GiftKey key);

  Future<void> deleteKey(int id);

  Future<void> deleteAllKeys();
}
