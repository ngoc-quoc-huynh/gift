part of 'key_cubit.dart';

sealed class const KeyState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const KeyLoadInProgress() extends KeyState;

final class const KeyLoadOnSuccess(final GiftKeyWithImage keyWithImage)
    extends KeyState {
  @override
  List<Object?> get props => [keyWithImage];
}

final class const KeyLoadOnFailure() extends KeyState;
