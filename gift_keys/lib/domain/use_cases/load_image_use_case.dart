import 'package:file/file.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';

class LoadImageUseCase {
  const LoadImageUseCase(this._imageRepository);

  final ImageRepository _imageRepository;

  File call(int id) => _imageRepository.loadImage(id);
}
