import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/src/domain/use_cases/watch_remaining_time_use_case.dart';

part 'countdown_state.dart';

/// Tracks the time left until the gift can be opened.
class CountdownCubit(final WatchRemainingTimeUseCase _watchRemainingTime)
    extends Cubit<CountdownState> {
  this : super(const CountdownLoadInProgress());

  StreamSubscription<Duration>? _subscription;

  /// Replaces the current countdown with one ending at [target].
  ///
  /// The future completes when listening starts. The countdown stops at
  /// [CountdownFinished], immediately if [target] has already passed.
  Future<void> watch(DateTime target) async {
    await _subscription?.cancel();
    _subscription = _watchRemainingTime(target).listen((remaining) {
      if (remaining > .zero) {
        emit(CountdownRunning(remaining));
      } else {
        emit(const CountdownFinished());
        unawaited(_subscription?.cancel());
      }
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
