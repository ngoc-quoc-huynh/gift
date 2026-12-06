import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_draft.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';

/// The persistent store of keys.
///
/// Ids are assigned on save and never reused. Every method throws
/// [KeyStorageException] if the storage fails.
abstract interface class KeyRepository {
  /// Emits all key metas, unsorted, on listen and after every change.
  Stream<List<GiftKeyMeta>> watchKeyMetas();

  /// Throws [KeyNotFoundException] if no key has [id].
  Future<GiftKey> loadKey(int id);

  /// Returns the meta of the new key.
  Future<GiftKeyMeta> saveKey(GiftKeyDraft draft);

  /// Throws [KeyNotFoundException] if no key has [id].
  Future<GiftKeyMeta> updateKey(GiftKeyDraft draft, {required int id});

  /// Deletes the key with [id], if there is one.
  Future<void> deleteKey(int id);

  Future<void> deleteAllKeys();
}
