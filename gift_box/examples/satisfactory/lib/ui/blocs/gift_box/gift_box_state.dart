part of 'gift_box_bloc.dart';

sealed class const GiftBoxState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const GiftBoxIdle() extends GiftBoxState;

final class const GiftBoxOpenOnSuccess() extends GiftBoxState;

final class const GiftBoxOpenOnFailure() extends GiftBoxState;

/// The card emulation stopped, e.g. after too many wrong PINs.
final class const GiftBoxEmulationOnFailure() extends GiftBoxState;
