import 'package:file/file.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';

class const DiscardPickedImageUseCase(final ImageRepository _imageRepository) {
  /// Deletes [image] unless it was saved.
  Future<void> call(File image) =>
      _imageRepository.deleteCompressedImage(image.path);
}
