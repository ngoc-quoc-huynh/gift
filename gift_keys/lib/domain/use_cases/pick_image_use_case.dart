import 'package:file/file.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';

class PickImageUseCase {
  const PickImageUseCase(this._imageRepository);

  final ImageRepository _imageRepository;

  /// Returns the picked image compressed to [minWidth], or `null` if none was
  /// picked.
  Future<File?> call({required int minWidth}) async {
    final image = await _imageRepository.pickImageFromGallery();
    if (image == null) {
      return null;
    }

    return await _imageRepository.compressImage(image.path, minWidth);
  }
}
