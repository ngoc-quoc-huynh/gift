import 'package:gift_keys/domain/repositories/image_repository.dart';

class ClearCacheUseCase {
  const ClearCacheUseCase(this._imageRepository);

  final ImageRepository _imageRepository;

  Future<void> call() => _imageRepository.clearCache();
}
