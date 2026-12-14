import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/ada_audio.dart';
import 'package:gift_box_satisfactory/ui/resources/assets.dart';

extension ShopItemExtension on ShopItem {
  String get image => switch (this) {
    .ada => Assets.ada,
    .coffeeCup => Assets.coffeeCup,
    .darkMode => Assets.darkMode,
    .germanDrive => Assets.germanDrive,
    .reset => Assets.reset,
    .musicTape => Assets.musicTape,
  };

  double get catalogHeight => switch (this) {
    .ada => 50,
    .musicTape => 85,
    .coffeeCup || .darkMode || .germanDrive || .reset => 100,
  };

  double get detailHeight => switch (this) {
    .ada => 100,
    .coffeeCup || .germanDrive => 175,
    .darkMode || .reset || .musicTape => 150,
  };

  String name(Translations t) => _texts(t).name;

  String description(Translations t) => _texts(t).description;

  /// The transcript segment at [index] of Ada's comment on this item.
  String comment(Translations t, int index) => _texts(t).comment[index];

  /// Ada's spoken comment. Its segments match those of [comment] by index.
  AdaAudio get adaAudio => switch (this) {
    .ada => const AdaAudio(Assets.adaAudio, [
      .zero,
      Duration(milliseconds: 6000),
    ]),
    .coffeeCup => const AdaAudio(Assets.coffeeCupAudio, [
      .zero,
      Duration(milliseconds: 5500),
      Duration(milliseconds: 11000),
    ]),
    .darkMode => const AdaAudio(Assets.darkModeAudio, [
      .zero,
      Duration(milliseconds: 7000),
    ]),
    .germanDrive => const AdaAudio(Assets.germanDriveAudio, [
      .zero,
      Duration(milliseconds: 7600),
    ]),
    .reset => const AdaAudio(Assets.resetAudio, [
      .zero,
      Duration(milliseconds: 6500),
    ]),
    .musicTape => const AdaAudio(Assets.musicTapeAudio, [
      .zero,
      Duration(milliseconds: 6500),
    ]),
  };

  ({String name, String description, List<String> comment}) _texts(
    Translations t,
  ) {
    final items = t.pages.shopCatalog.items;

    return switch (this) {
      .ada => (
        name: items.ada.name,
        description: items.ada.description,
        comment: items.ada.comment,
      ),
      .coffeeCup => (
        name: items.coffeeCup.name,
        description: items.coffeeCup.description,
        comment: items.coffeeCup.comment,
      ),
      .darkMode => (
        name: items.darkMode.name,
        description: items.darkMode.description,
        comment: items.darkMode.comment,
      ),
      .germanDrive => (
        name: items.germanDrive.name,
        description: items.germanDrive.description,
        comment: items.germanDrive.comment,
      ),
      .reset => (
        name: items.reset.name,
        description: items.reset.description,
        comment: items.reset.comment,
      ),
      .musicTape => (
        name: items.musicTape.name,
        description: items.musicTape.description,
        comment: items.musicTape.comment,
      ),
    };
  }
}
