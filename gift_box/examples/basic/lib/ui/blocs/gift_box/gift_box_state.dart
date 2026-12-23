part of 'gift_box_cubit.dart';

sealed class const GiftBoxState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const GiftBoxWaiting() extends GiftBoxState;

final class const GiftBoxOpened() extends GiftBoxState;

/// Counts the wrong keys, so that each one is a new state and shakes the gift.
final class const GiftBoxWrongKey(final int count) extends GiftBoxState {
  @override
  List<Object?> get props => [count];
}

/// The card emulation stopped, e.g. after too many wrong PINs.
final class const GiftBoxEmulationOnFailure() extends GiftBoxState;
