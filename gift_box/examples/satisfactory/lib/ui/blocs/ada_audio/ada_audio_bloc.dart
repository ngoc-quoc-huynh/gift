import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:gift_box_satisfactory/domain/use_cases/create_audio_playback_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_purchased_items_use_case.dart';
import 'package:gift_box_satisfactory/ui/resources/ada_audio.dart';
import 'package:gift_box_satisfactory/ui/resources/assets.dart';
import 'package:gift_box_satisfactory/ui/utils/shop_item_extension.dart';
import 'package:stream_transform/stream_transform.dart';

part 'ada_audio_event.dart';
part 'ada_audio_state.dart';

class AdaAudioBloc(
  final LoadPurchasedItemsUseCase _loadPurchasedItems,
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
  StreamSubscription<Duration>? _positionSub;

  Future<void> _onAdaAudioPlaybackEvent(
    AdaAudioPlaybackEvent event,
    Emitter<AdaAudioState> emit,
  ) async {
    try {
      await switch (event) {
        AdaAudioPlayUnlockEvent(:final item) => _playUnlock(item, emit),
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
  Future<void> _playUnlock(ShopItem item, Emitter<AdaAudioState> emit) async {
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
    final isUnlocked = await _isUnlocked();
    if (!isUnlocked || emit.isDone) {
      return;
    }

    final playback = _playback = _createAudioPlayback();
    emit(AdaAudioPlaying(item, 0));

    await playback.load(Assets.unlockAudio);
    if (emit.isDone) {
      return;
    }
    await playback.play();
  }

  Future<void> _playMain(Emitter<AdaAudioState> emit) async {
    final state = this.state;
    final playback = _playback;
    if (state is! AdaAudioPlaying || playback == null) {
      return;
    }

    final audio = state.item.adaAudio;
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
    if (state case AdaAudioPlaying(:final item)) {
      emit(AdaAudioPlaying(item, event.segment));
    }
  }

  Future<bool> _isUnlocked() async {
    final purchasedItems = await _loadPurchasedItems();
    return purchasedItems.contains(ShopItem.ada);
  }

  void _setTranscriptUpdates(AudioPlayback playback, AdaAudio audio) =>
      _positionSub = playback.positions
          .throttle(const Duration(milliseconds: 500))
          .listen((position) {
            final segment = audio.segmentOffsets.lastIndexWhere(
              (offset) => position >= offset,
            );

            if (segment >= 0) {
              add(AdaAudioUpdateTranscript(segment));
            }
          });

  Future<void> _cleanUp() async {
    final done = Future.wait([
      ?_playback?.dispose(),
      ?_positionSub?.cancel(),
    ]);
    _playback = null;
    _positionSub = null;
    await done;
  }

  @override
  Future<void> close() async {
    await _cleanUp();
    await super.close();
  }
}
