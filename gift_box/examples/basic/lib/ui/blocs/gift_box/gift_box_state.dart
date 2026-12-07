part of 'gift_box_cubit.dart';

sealed class const GiftBoxState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const GiftBoxWaiting() extends GiftBoxState;

final class const GiftBoxOpened() extends GiftBoxState;

final class const GiftBoxWrongKey() extends GiftBoxState;

/// The card emulation stopped, e.g. after too many wrong PINs.
final class const GiftBoxEmulationOnFailure() extends GiftBoxState;
