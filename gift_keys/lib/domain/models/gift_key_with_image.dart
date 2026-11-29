import 'package:equatable/equatable.dart';
import 'package:file/file.dart';
import 'package:gift_keys/domain/models/gift_key.dart';

/// A key with the file of its image, which may not exist.
final class const GiftKeyWithImage({
  required final GiftKey giftKey,
  required final File image,
}) extends Equatable {
  // File has no value equality, so compare by path.
  @override
  List<Object?> get props => [giftKey, image.path];
}
