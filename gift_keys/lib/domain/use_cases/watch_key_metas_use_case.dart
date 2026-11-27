import 'package:gift_keys/domain/models/key_meta.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class WatchKeyMetasUseCase {
  const WatchKeyMetasUseCase(this._keyRepository);

  final KeyRepository _keyRepository;

  Stream<List<GiftKeyMeta>> call() =>
      _keyRepository.watchKeyMetas().map((metas) => [...metas]..sort());
}
