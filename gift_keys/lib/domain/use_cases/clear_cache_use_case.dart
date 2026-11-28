import 'package:gift_keys/domain/repositories/image_repository.dart';

class const ClearCacheUseCase(final ImageRepository _imageRepository) {
  Future<void> call() => _imageRepository.clearCache();
}
