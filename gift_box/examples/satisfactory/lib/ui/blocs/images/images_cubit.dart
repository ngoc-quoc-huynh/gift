import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_carousel_images_use_case.dart';

part 'images_state.dart';

class ImagesCubit extends Cubit<ImagesState> {
  ImagesCubit(this._loadCarouselImages) : super(const ImagesLoadInProgress());

  final LoadCarouselImagesUseCase _loadCarouselImages;

  Future<void> load() async {
    final paths = await _loadCarouselImages();
    if (!isClosed) {
      emit(ImagesLoadOnSuccess(paths));
    }
  }
}
