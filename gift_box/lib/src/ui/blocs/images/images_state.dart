part of 'images_cubit.dart';

/// Loading progress for the carousel photo paths.
sealed class const ImagesState() extends Equatable {
  @override
  List<Object?> get props => [];
}

/// The photo paths are not available yet.
final class const ImagesLoadInProgress() extends ImagesState;

/// The loaded image [paths], empty if there are none or loading failed.
final class const ImagesLoadOnSuccess(final List<String> paths)
    extends ImagesState {
  @override
  List<Object?> get props => [paths];
}
