import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/blocs/app_bloc_observer.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

// ignore_for_file: missing-test-assertion, verify is sufficient.

void main() {
  test('onError logs the error.', () {
    final loggerRepository = MockLoggerRepository();
    final cubit = _Cubit();
    addTearDown(cubit.close);
    final error = StateError('bug');

    AppBlocObserver(loggerRepository).onError(cubit, error, StackTrace.empty);

    verify(
      () => loggerRepository.logError(
        any(),
        error: error,
        stackTrace: StackTrace.empty,
      ),
    ).called(1);
  });
}

final class _Cubit extends Cubit<int> {
  _Cubit() : super(0);
}
