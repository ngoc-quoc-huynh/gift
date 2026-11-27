import 'package:file/file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/use_cases/load_image_use_case.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';

/// Holds the image selected in the key form.
class ImageCubit extends Cubit<File?> {
  ImageCubit(this._loadImage, this._pickImage) : super(null);

  final LoadImageUseCase _loadImage;
  final PickImageUseCase _pickImage;

  void load(int id) => emit(_loadImage(id));

  /// Keeps the current image when picking fails; the repository logs why.
  Future<void> pick({required int minWidth}) async {
    try {
      final image = await _pickImage(minWidth: minWidth);
      if (image != null && !isClosed) {
        emit(image);
      }
    } on AppException {
      return;
    }
  }
}
