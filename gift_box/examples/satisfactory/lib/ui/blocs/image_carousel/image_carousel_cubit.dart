import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Counts the carousel forward. Pure UI timing, so it needs no use case.
class ImageCarouselCubit({required final Duration imageDuration})
    extends Cubit<int> {
  this : super(0);

  Timer? _timer;

  void init() {
    _cancelTimer();
    _timer = Timer.periodic(imageDuration, (_) => emit(state + 1));
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    _cancelTimer();
    return super.close();
  }
}
