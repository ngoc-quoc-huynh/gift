import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Counts the carousel forward. Pure UI timing, so it needs no use case.
class ImageCarouselCubit() extends Cubit<int> {
  this : super(0);

  Timer? _timer;

  void init(Duration imageDuration) {
    _timer?.cancel();
    _timer = Timer.periodic(imageDuration, (_) => emit(state + 1));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
