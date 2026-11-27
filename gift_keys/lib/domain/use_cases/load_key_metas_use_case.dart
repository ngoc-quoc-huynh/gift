import 'package:gift_keys/domain/models/key_meta.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

final class LoadKeyMetasUseCase {
  const LoadKeyMetasUseCase(this._keyRepository);

  final KeyRepository _keyRepository;

  Future<List<GiftKeyMeta>> call() async =>
      (await _keyRepository.loadKeyMetas())..sort();
}
