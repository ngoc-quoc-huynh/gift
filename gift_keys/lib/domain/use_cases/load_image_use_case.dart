import 'package:file/file.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';

class const LoadImageUseCase(final ImageRepository _imageRepository) {
  File call(int id) => _imageRepository.loadImage(id);
}
