import 'package:gift_keys/domain/models/gift_key_draft.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class const UpdateKeyUseCase(
  final KeyRepository _keyRepository,
  final ImageRepository _imageRepository,
) {
  /// Updates the key with [id] and moves the image at [imagePath] to it.
  ///
  /// If the image cannot be saved, the key stays updated with its old image.
  Future<GiftKeyMetaWithImage> call(
    GiftKeyDraft draft, {
    required int id,
    required String imagePath,
  }) async {
    final meta = await _keyRepository.updateKey(draft, id: id);
    // Moved last, so a failed update keeps the picked image for a retry.
    await _imageRepository.saveImage(imagePath, id: id);

    return GiftKeyMetaWithImage(
      meta: meta,
      image: _imageRepository.imageFile(id),
    );
  }
}
