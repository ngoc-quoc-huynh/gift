import 'package:equatable/equatable.dart';
import 'package:file/file.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/use_cases/load_image_use_case.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';

part 'image_state.dart';

class ImageCubit(
  final LoadImageUseCase _loadImage,
  final PickImageUseCase _pickImage,
) extends Cubit<ImageState> {
  this : super(const ImageInitial());

  void load(int id) => emit(ImageLoadOnSuccess(_loadImage(id)));

  Future<void> pick({required int minWidth}) async {
    if (state is ImagePickInProgress) return;

    emit(const ImagePickInProgress());
    try {
      final image = await _pickImage(minWidth: minWidth);
      if (isClosed) return;
      emit(image == null ? const ImageInitial() : ImagePickOnSuccess(image));
    } on ImagePickException {
      if (!isClosed) emit(const ImagePickOnFailure());
    }
  }
}
