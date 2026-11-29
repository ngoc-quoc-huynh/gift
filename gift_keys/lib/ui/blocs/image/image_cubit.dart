import 'package:equatable/equatable.dart';
import 'package:file/file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';

part 'image_state.dart';

class ImageCubit(final PickImageUseCase _pickImage) extends Cubit<ImageState> {
  this : super(const ImageInitial());

  Future<void> pick({required int minWidth}) async {
    if (state is ImagePickInProgress) return;

    emit(const ImagePickInProgress());
    try {
      final image = await _pickImage(minWidth: minWidth);
      if (isClosed) return;
      emit(image == null ? const ImageInitial() : ImagePickOnSuccess(image));
    } catch (error, stackTrace) {
      if (!isClosed) emit(const ImagePickOnFailure());
      if (error is! AppException) Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
