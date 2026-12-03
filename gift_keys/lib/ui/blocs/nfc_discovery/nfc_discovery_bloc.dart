import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
import 'package:gift_keys/domain/use_cases/connect_gift_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/watch_nfc_tags_use_case.dart';

part 'nfc_discovery_event.dart';
part 'nfc_discovery_state.dart';

class NfcDiscoveryBloc(
  final WatchNfcTagsUseCase _watchNfcTags,
  final ConnectGiftKeyUseCase _connectGiftKey,
) extends Bloc<NfcDiscoveryEvent, NfcDiscoveryState> {
  this : super(const NfcDiscoveryLoadInProgress()) {
    on<_NfcDiscoveryLifecycleEvent>(
      _onLifecycleEvent,
      transformer: sequential(),
    );
    on<NfcDiscoverySendCommandEvent>(
      _onNfcDiscoverySendCommandEvent,
      transformer: droppable(),
    );
  }

  StreamSubscription<void>? _sub;

  /// Kept out of the states, so no state shows the AID or the PIN.
  ({String aid, String password})? _credentials;

  /// Bumped when the key changes or discovery fails, so a connect that
  /// finishes afterwards is dropped.
  var _generation = 0;

  Future<void> _onLifecycleEvent(
    _NfcDiscoveryLifecycleEvent event,
    Emitter<NfcDiscoveryState> emit,
  ) async {
    switch (event) {
      case NfcDiscoveryInitializeEvent(:final aid, :final password):
        final credentials = (aid: aid, password: password);
        if (credentials == _credentials) return;
        _generation++;
        _credentials = credentials;
        emit(const NfcDiscoveryLoadInProgress());
        await _cancelSub();
        emit(const NfcDiscoveryConnectInProgress());
        _listen();
      case NfcDiscoveryPauseEvent():
        // Cancels instead of pausing, so the reader turns off and tags seen
        // in the meantime are not replayed.
        await _cancelSub();
      case NfcDiscoveryResumeEvent():
        if (_sub == null && _wantsTags) _listen();
      case NfcDiscoveryFailEvent():
        _generation++;
        await _cancelSub();
        emit(const NfcDiscoveryLoadOnFailure());
      case NfcDiscoveryInterruptEvent():
        if (_wantsTags) emit(const NfcDiscoveryConnectInterrupted());
    }
  }

  bool get _wantsTags => switch (state) {
    NfcDiscoveryConnectInProgress() ||
    NfcDiscoveryConnectOnFailure() ||
    NfcDiscoveryConnectInterrupted() => true,
    NfcDiscoveryLoadInProgress() ||
    NfcDiscoveryLoadOnFailure() ||
    NfcDiscoveryConnectOnSuccess() => false,
  };

  void _listen() {
    _sub = _watchNfcTags().listen(
      (_) => add(const NfcDiscoverySendCommandEvent()),
      onError: _onWatchNfcTagsError,
      onDone: () => add(const NfcDiscoveryFailEvent()),
    );
  }

  void _onWatchNfcTagsError(Object error, StackTrace stackTrace) {
    switch (error) {
      case NfcConnectionException():
        add(const NfcDiscoveryInterruptEvent());
      case NfcUnavailableException():
        add(const NfcDiscoveryFailEvent());
      default:
        add(const NfcDiscoveryFailEvent());
        Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> _onNfcDiscoverySendCommandEvent(
    NfcDiscoverySendCommandEvent event,
    Emitter<NfcDiscoveryState> emit,
  ) async {
    if (_credentials case (:final aid, :final password) when _wantsTags) {
      final generation = _generation;
      emit(const NfcDiscoveryConnectInProgress());

      final result = await _connect(aid: aid, password: password);
      if (generation != _generation) return;

      emit(result);
      if (result is NfcDiscoveryConnectOnSuccess) await _cancelSub();
    }
  }

  Future<NfcDiscoveryState> _connect({
    required String aid,
    required String password,
  }) async {
    try {
      return await _connectGiftKey(aid: aid, password: password)
          ? const NfcDiscoveryConnectOnSuccess()
          : const NfcDiscoveryConnectOnFailure();
    } on NfcConnectionException {
      return const NfcDiscoveryConnectInterrupted();
    }
  }

  Future<void> _cancelSub() async {
    final cancel = _sub?.cancel();
    _sub = null;
    await cancel;
  }

  @override
  Future<void> close() async {
    await _cancelSub();
    await super.close();
  }
}
