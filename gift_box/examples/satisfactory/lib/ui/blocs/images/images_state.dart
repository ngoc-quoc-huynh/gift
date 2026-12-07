part of 'images_cubit.dart';

sealed class const ImagesState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const ImagesLoadInProgress() extends ImagesState;

final class const ImagesLoadOnSuccess(final List<String> paths)
    extends ImagesState {
  @override
  List<Object?> get props => [paths];
}
