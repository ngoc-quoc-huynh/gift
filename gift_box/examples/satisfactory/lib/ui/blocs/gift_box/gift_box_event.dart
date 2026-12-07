part of 'gift_box_bloc.dart';

@immutable
sealed class const GiftBoxEvent();

final class const GiftBoxInitializeEvent({
  required final String aid,
  required final String pin,
}) extends GiftBoxEvent;

final class const GiftBoxOpenCorrectEvent() extends GiftBoxEvent;

final class const GiftBoxOpenWrongEvent() extends GiftBoxEvent;

final class const GiftBoxIdleEvent() extends GiftBoxEvent;

final class const GiftBoxEmulationFailedEvent() extends GiftBoxEvent;
