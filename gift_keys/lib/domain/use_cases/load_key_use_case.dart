import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class const LoadKeyUseCase(
  final KeyRepository _keyRepository,
  final ImageRepository _imageRepository,
) {
  Future<GiftKeyWithImage> call(int id) async => GiftKeyWithImage(
    giftKey: await _keyRepository.loadKey(id),
    image: _imageRepository.imageFile(id),
  );
}
