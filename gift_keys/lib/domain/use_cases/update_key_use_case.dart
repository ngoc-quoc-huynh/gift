import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class const UpdateKeyUseCase(
  final KeyRepository _keyRepository,
  final ImageRepository _imageRepository,
) {
  Future<GiftKeyMetaWithImage> call({
    required int id,
    required String imagePath,
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  }) async {
    // Move the image first, so watchers see the new row with its image.
    await _imageRepository.saveImage(imagePath, id: id);

    final meta = await _keyRepository.updateKey(
      GiftKey(
        id: id,
        name: name,
        birthday: birthday,
        aid: aid,
        password: password,
      ),
    );
    return GiftKeyMetaWithImage(
      meta: meta,
      image: _imageRepository.imageFile(id),
    );
  }
}
