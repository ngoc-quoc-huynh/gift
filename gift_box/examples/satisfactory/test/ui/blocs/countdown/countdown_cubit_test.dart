import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/blocs/countdown/countdown_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final watchRemainingTime = MockWatchRemainingTimeUseCase();
  final birthday = DateTime(2025);

  setUpAll(() => registerFallbackValue(DateTime(0)));

  tearDown(() => reset(watchRemainingTime));

  test(
    'initial state is CountdownLoadInProgress.',
    () => expect(
      CountdownCubit(watchRemainingTime).state,
      const CountdownLoadInProgress(),
    ),
  );

  blocTest<CountdownCubit, CountdownState>(
    'watch emits the remaining time and finishes at zero.',
    setUp: () => when(() => watchRemainingTime(birthday)).thenAnswer(
      (_) => Stream.fromIterable(const [
        Duration(seconds: 2),
        Duration(seconds: 1),
        Duration.zero,
      ]),
    ),
    build: () => CountdownCubit(watchRemainingTime),
    act: (cubit) => cubit.watch(birthday),
    expect: () => const [
      CountdownRunning(Duration(seconds: 2)),
      CountdownRunning(Duration(seconds: 1)),
      CountdownFinished(),
    ],
  );

  blocTest<CountdownCubit, CountdownState>(
    'watch emits CountdownFinished when the date has passed.',
    setUp: () => when(
      () => watchRemainingTime(birthday),
    ).thenAnswer((_) => Stream.value(const Duration(seconds: -1))),
    build: () => CountdownCubit(watchRemainingTime),
    act: (cubit) => cubit.watch(birthday),
    expect: () => const [CountdownFinished()],
  );
}
