import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class const AddKeyUseCase(
  final KeyRepository _keyRepository,
  final ImageRepository _imageRepository,
) {
  Future<GiftKeyMetaWithImage> call({
    required String imagePath,
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  }) async {
    final meta = await _keyRepository.saveKey(
      name: name,
      birthday: birthday,
      aid: aid,
      password: password,
    );
    try {
      await _imageRepository.saveImage(imagePath, id: meta.id);
    } on AppException {
      // Remove the key, so a retry does not add a duplicate without an image.
      await _keyRepository.deleteKey(meta.id);
      rethrow;
    }

    return GiftKeyMetaWithImage(
      meta: meta,
      image: _imageRepository.imageFile(meta.id),
    );
  }
}
