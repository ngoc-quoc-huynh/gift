import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_remaining_time_use_case.dart';

part 'countdown_state.dart';

class CountdownCubit extends Cubit<CountdownState> {
  CountdownCubit(this._watchRemainingTime)
    : super(const CountdownLoadInProgress());

  final WatchRemainingTimeUseCase _watchRemainingTime;
  StreamSubscription<Duration>? _subscription;

  Future<void> watch(DateTime target) async {
    await _subscription?.cancel();
    _subscription = _watchRemainingTime(target).listen((remaining) async {
      if (remaining > Duration.zero) {
        emit(CountdownRunning(remaining));
      } else {
        await _subscription?.cancel();
        emit(const CountdownFinished());
      }
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
