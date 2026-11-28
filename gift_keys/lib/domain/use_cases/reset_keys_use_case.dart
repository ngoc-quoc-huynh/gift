import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class ResetKeysUseCase {
  const ResetKeysUseCase(this._keyRepository, this._imageRepository);

  final KeyRepository _keyRepository;
  final ImageRepository _imageRepository;

  Future<void> call() async {
    await Future.wait([
      _keyRepository.deleteKeys(),
      _imageRepository.deleteAllImages(),
    ]);
  }
}
