import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_ada_audio_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the audio of the item.', () async {
    final shopRepository = MockShopRepository();
    const audio = AdaAudio('a.mp3', [.zero]);
    when(
      () => shopRepository.loadAdaAudio(ShopItem.ada),
    ).thenAnswer((_) async => audio);

    expect(await LoadAdaAudioUseCase(shopRepository)(ShopItem.ada), audio);
  });
}
