import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/src/domain/exceptions/carousel_image_exception.dart';
import 'package:gift_box/src/domain/use_cases/load_carousel_images_use_case.dart';

part 'images_state.dart';

/// Supplies the carousel with photo paths in display order.
class ImagesCubit(final LoadCarouselImagesUseCase _loadCarouselImages)
    extends Cubit<ImagesState> {
  this : super(const ImagesLoadInProgress());

  /// Emits [ImagesLoadOnSuccess] with shuffled paths.
  ///
  /// A [CarouselImageException] produces an empty list so the countdown
  /// can continue without photos.
  Future<void> load() async {
    List<String> paths;
    try {
      paths = await _loadCarouselImages();
    } on CarouselImageException {
      // The countdown still works without photos.
      paths = const [];
    }
    if (!isClosed) {
      emit(ImagesLoadOnSuccess(paths));
    }
  }
}
