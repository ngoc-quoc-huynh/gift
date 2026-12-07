part of 'image_carousel_cubit.dart';

class const ImageCarouselState({
  required final int index,
  required final bool isReverse,
}) extends Equatable {
  @override
  List<Object?> get props => [index, isReverse];
}
