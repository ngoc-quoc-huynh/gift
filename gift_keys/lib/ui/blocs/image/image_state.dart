part of 'image_cubit.dart';

@immutable
sealed class const ImageState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const ImageInitial() extends ImageState;

// File has no value equality, so states compare by path.
final class const ImageLoadOnSuccess(final File file) extends ImageState {
  @override
  List<Object?> get props => [file.path];
}

final class const ImagePickInProgress() extends ImageState;

final class const ImagePickOnSuccess(final File file) extends ImageState {
  @override
  List<Object?> get props => [file.path];
}

final class const ImagePickOnFailure() extends ImageState;
