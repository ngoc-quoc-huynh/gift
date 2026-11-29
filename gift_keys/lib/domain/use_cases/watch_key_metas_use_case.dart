import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class const WatchKeyMetasUseCase(
  final KeyRepository _keyRepository,
  final ImageRepository _imageRepository,
) {
  /// Emits the metas sorted, each with its image.
  Stream<List<GiftKeyMetaWithImage>> call() =>
      _keyRepository.watchKeyMetas().map(
        (metas) => [
          for (final meta in [...metas]..sort())
            GiftKeyMetaWithImage(
              meta: meta,
              image: _imageRepository.imageFile(meta.id),
            ),
        ],
      );
}
