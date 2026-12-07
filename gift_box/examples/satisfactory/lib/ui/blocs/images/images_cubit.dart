import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_carousel_images_use_case.dart';

part 'images_state.dart';

class ImagesCubit(final LoadCarouselImagesUseCase _loadCarouselImages)
    extends Cubit<ImagesState> {
  this : super(const ImagesLoadInProgress());

  Future<void> load() async {
    final paths = await _loadCarouselImages();
    if (!isClosed) {
      emit(ImagesLoadOnSuccess(paths));
    }
  }
}
