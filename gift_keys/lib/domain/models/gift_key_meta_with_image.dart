import 'package:equatable/equatable.dart';
import 'package:file/file.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';

/// A key's metadata with the file of its image, which may not exist.
final class const GiftKeyMetaWithImage({
  required final GiftKeyMeta meta,
  required final File image,
}) extends Equatable {
  // File has no value equality, so compare by path.
  @override
  List<Object?> get props => [meta, image.path];
}
