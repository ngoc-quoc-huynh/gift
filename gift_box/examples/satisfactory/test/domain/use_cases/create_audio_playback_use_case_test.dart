import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/use_cases/create_audio_playback_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('creates a playback.', () {
    final audioRepository = MockAudioRepository();
    final playback = MockAudioPlayback();
    when(audioRepository.createPlayback).thenReturn(playback);

    expect(CreateAudioPlaybackUseCase(audioRepository).call(), playback);
  });
}
