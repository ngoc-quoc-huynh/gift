import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:gift_box_satisfactory/domain/use_cases/create_audio_playback_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_ada_audio_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_purchased_item_ids_use_case.dart';
import 'package:stream_transform/stream_transform.dart';

part 'ada_audio_event.dart';
part 'ada_audio_state.dart';

class AdaAudioBloc(
  final LoadAdaAudioUseCase _loadAdaAudio,
  final LoadPurchasedItemIdsUseCase _loadPurchasedItemIds,
  final CreateAudioPlaybackUseCase _createAudioPlayback,
) extends Bloc<AdaAudioEvent, AdaAudioState> {
  this : super(const AdaAudioIdle()) {
    on<AdaAudioPlaybackEvent>(
      _onAdaAudioPlaybackEvent,
      transformer: restartable(),
    );
    on<AdaAudioUpdateTranscript>(
      _onAdaAudioUpdateTranscript,
      transformer: restartable(),
    );
  }

  AudioPlayback? _playback;
  AdaAudio? _audio;
  StreamSubscription<Duration>? _positionSub;

  Future<void> _onAdaAudioPlaybackEvent(
    AdaAudioPlaybackEvent event,
    Emitter<AdaAudioState> emit,
  ) async {
    try {
      await switch (event) {
        AdaAudioPlayUnlockEvent(:final id) => _playUnlock(id, emit),
        AdaAudioPlayMainEvent() => _playMain(emit),
      };
    } on AppException {
      // The audio is optional, so Ada just stops talking.
      if (!emit.isDone) {
        emit(const AdaAudioIdle());
        await _cleanUp();
      }
    }
  }

  // A restarted handler keeps running after its awaits, so it checks
  // emit.isDone before touching the playback of the next one.
  Future<void> _playUnlock(ShopItemId id, Emitter<AdaAudioState> emit) async {
    final state = this.state;
    emit(const AdaAudioIdle());

    // We need to wait a tiny moment for the Overlay widget destroy, otherwise
    // the Rive animation will freeze.
    if (state is AdaAudioPlaying) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (emit.isDone) {
        return;
      }
    }

    await _cleanUp();
    if (emit.isDone || !await _isUnlocked() || emit.isDone) {
      return;
    }

    final audio = await _loadAdaAudio(id);
    if (emit.isDone) {
      return;
    }
    final playback = _playback = _createAudioPlayback();
    _audio = audio;
    emit(AdaAudioPlaying(id, 0));

    await playback.load('assets/audios/ada/unlock.mp3');
    if (emit.isDone) {
      return;
    }
    await playback.play();
  }

  Future<void> _playMain(Emitter<AdaAudioState> emit) async {
    final playback = _playback;
    final audio = _audio;
    if (state is! AdaAudioPlaying || playback == null || audio == null) {
      return;
    }

    await playback.load(audio.path);
    if (emit.isDone) {
      return;
    }
    _setTranscriptUpdates(playback, audio);
    await playback.play();
    if (emit.isDone) {
      return;
    }

    emit(const AdaAudioIdle());
    await _cleanUp();
  }

  void _onAdaAudioUpdateTranscript(
    AdaAudioUpdateTranscript event,
    Emitter<AdaAudioState> emit,
  ) {
    if (state case AdaAudioPlaying(:final id)) {
      emit(AdaAudioPlaying(id, event.segment));
    }
  }

  Future<bool> _isUnlocked() async {
    final purchasedItems = await _loadPurchasedItemIds();
    return purchasedItems.contains(ShopItemId.ada);
  }

  void _setTranscriptUpdates(AudioPlayback playback, AdaAudio audio) =>
      _positionSub = playback.positions
          .throttle(const Duration(milliseconds: 500))
          .listen((position) {
            final segment = audio.transcript.lastIndexWhere(
              (transcript) => position >= transcript.offset,
            );

            if (segment >= 0) {
              add(AdaAudioUpdateTranscript(segment));
            }
          });

  Future<void> _cleanUp() async {
    await Future.wait([
      ?_playback?.dispose(),
      ?_positionSub?.cancel(),
    ]);
    _playback = null;
    _audio = null;
    _positionSub = null;
  }

  @override
  Future<void> close() async {
    await _cleanUp();
    await super.close();
  }
}
