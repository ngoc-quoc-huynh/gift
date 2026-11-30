import 'package:equatable/equatable.dart';
import 'package:file/file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/use_cases/discard_picked_image_use_case.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';

part 'image_state.dart';

/// Owns the images it picks: each pick replaces the earlier one, and closing
/// discards the last one unless it was saved.
class ImageCubit(
  final PickImageUseCase _pickImage,
  final DiscardPickedImageUseCase _discardPickedImage,
) extends Cubit<ImageState> {
  this : super(const ImageInitial());

  File? _picked;

  Future<void> pick({required int minWidth}) async {
    if (state is ImagePickInProgress) return;

    emit(const ImagePickInProgress());
    try {
      final image = await _pickImage(minWidth: minWidth, replacing: _picked);
      if (isClosed) {
        if (image != null) await _discardPickedImage(image);
        return;
      }
      if (image != null) _picked = image;
      emit(image == null ? const ImageInitial() : ImagePickOnSuccess(image));
    } catch (error, stackTrace) {
      if (!isClosed) emit(const ImagePickOnFailure());
      if (error is! AppException) Error.throwWithStackTrace(error, stackTrace);
    }
  }

  @override
  Future<void> close() async {
    // Closes first, so a pick that completes meanwhile discards itself.
    await super.close();
    if (_picked case final picked?) await _discardPickedImage(picked);
  }
}
