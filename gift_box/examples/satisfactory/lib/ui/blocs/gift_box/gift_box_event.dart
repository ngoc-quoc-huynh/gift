part of 'gift_box_bloc.dart';

@immutable
sealed class GiftBoxEvent {
  const GiftBoxEvent();
}

final class GiftBoxInitializeEvent extends GiftBoxEvent {
  const GiftBoxInitializeEvent({required this.aid, required this.pin});

  final String aid;
  final String pin;
}

final class GiftBoxOpenCorrectEvent extends GiftBoxEvent {
  const GiftBoxOpenCorrectEvent();
}

final class GiftBoxOpenWrongEvent extends GiftBoxEvent {
  const GiftBoxOpenWrongEvent();
}

final class GiftBoxIdleEvent extends GiftBoxEvent {
  const GiftBoxIdleEvent();
}

final class GiftBoxEmulationFailedEvent extends GiftBoxEvent {
  const GiftBoxEmulationFailedEvent();
}
