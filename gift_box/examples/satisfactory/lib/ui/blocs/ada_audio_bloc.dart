import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/models/ada_audio.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:gift_box_satisfactory/domain/use_cases/create_audio_playback_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_ada_audio_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_purchased_item_ids_use_case.dart';
import 'package:stream_transform/stream_transform.dart';

part 'ada_audio_event.dart';
part 'ada_audio_state.dart';

class AdaAudioBloc extends Bloc<AdaAudioEvent, AdaAudioState> {
  AdaAudioBloc(
    this._loadAdaAudio,
    this._loadPurchasedItemIds,
    this._createAudioPlayback,
  ) : super(const AdaAudioIdle()) {
    on<AdaAudioPlayUnlockEvent>(
      _onAdaAudioPlayUnlockEvent,
      transformer: restartable(),
    );
    on<AdaAudioPlayMainEvent>(
      _onAdaAudioPlayMainEvent,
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
  final LoadAdaAudioUseCase _loadAdaAudio;
  final LoadPurchasedItemIdsUseCase _loadPurchasedItemIds;
  final CreateAudioPlaybackUseCase _createAudioPlayback;

  Future<void> _onAdaAudioPlayUnlockEvent(
    AdaAudioPlayUnlockEvent event,
    Emitter<AdaAudioState> emit,
  ) async {
    final state = this.state;
    emit(const AdaAudioIdle());

    // We need to wait a tiny moment for the Overlay widget destroy, otherwise
    // the Rive animation will freeze.
    if (state is AdaAudioPlaying) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    await _cleanUp();

    if (!await _isUnlocked()) {
      return;
    }

    _playback = _createAudioPlayback();

    _audio = await _loadAdaAudio(event.id);
    emit(AdaAudioPlaying(ShopItemId.byId(event.id), 0));

    await _playUnlockAudio();
  }

  Future<void> _onAdaAudioPlayMainEvent(
    AdaAudioPlayMainEvent event,
    Emitter<AdaAudioState> emit,
  ) async {
    if (state is! AdaAudioPlaying) {
      return;
    }

    _setTranscriptUpdates();
    await _playback!.play(_audio!.path);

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

  Future<void> _playUnlockAudio() async {
    await _playback!.play('assets/audios/ada/unlock.mp3');
  }

  Future<bool> _isUnlocked() async {
    final purchasedItems = await _loadPurchasedItemIds();
    return purchasedItems.contains(ShopItemId.ada);
  }

  void _setTranscriptUpdates() => _positionSub = _playback!.positions
      .throttle(const Duration(milliseconds: 500))
      .listen((position) {
        final segment = _audio!.transcript.lastIndexWhere(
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
