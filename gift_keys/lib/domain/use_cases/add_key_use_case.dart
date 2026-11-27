import 'package:gift_keys/domain/models/key_meta.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

final class AddKeyUseCase {
  const AddKeyUseCase(this._keyRepository, this._imageRepository);

  final KeyRepository _keyRepository;
  final ImageRepository _imageRepository;

  Future<GiftKeyMeta> call({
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
    await _imageRepository.moveImageToAppDir(imagePath, meta.id);

    return meta;
  }
}
