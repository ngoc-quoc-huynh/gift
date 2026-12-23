part of 'gift_box_bloc.dart';

sealed class const GiftBoxState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const GiftBoxIdle() extends GiftBoxState;

final class const GiftBoxOpenOnSuccess() extends GiftBoxState;

/// Counts the wrong keys, so that each one is a new state and shakes the gift.
final class const GiftBoxOpenOnFailure(final int wrongKeys)
    extends GiftBoxState {
  @override
  List<Object?> get props => [wrongKeys];
}

/// The card emulation stopped, e.g. after too many wrong PINs.
final class const GiftBoxEmulationOnFailure() extends GiftBoxState;
