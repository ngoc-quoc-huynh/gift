import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class const WatchKeyMetasUseCase(final KeyRepository _keyRepository) {
  Stream<List<GiftKeyMeta>> call() =>
      _keyRepository.watchKeyMetas().map((metas) => [...metas]..sort());
}
