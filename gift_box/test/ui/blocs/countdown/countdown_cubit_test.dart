import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final watchRemainingTime = MockWatchRemainingTimeUseCase();
  final birthday = DateTime(2025);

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

  group('stops the running countdown', () {
    late StreamController<Duration> remaining;
    late CountdownCubit cubit;

    setUp(() async {
      remaining = StreamController<Duration>();
      when(
        () => watchRemainingTime(birthday),
      ).thenAnswer((_) => remaining.stream);
      cubit = CountdownCubit(watchRemainingTime);
      await cubit.watch(birthday);
      expect(remaining.hasListener, isTrue);
    });

    tearDown(() async {
      await cubit.close();
      await remaining.close();
    });

    test('when watch starts a new one.', () async {
      final newDate = DateTime(2026);
      when(() => watchRemainingTime(newDate)).thenAnswer(
        (_) => Stream.value(const Duration(days: 1)),
      );

      await cubit.watch(newDate);
      await pumpEventQueue();

      expect(remaining.hasListener, isFalse);
      expect(cubit.state, const CountdownRunning(Duration(days: 1)));
    });

    test('when the time is up.', () async {
      remaining.add(Duration.zero);
      await pumpEventQueue();

      expect(remaining.hasListener, isFalse);
      expect(cubit.state, const CountdownFinished());
    });

    test('on close.', () async {
      await cubit.close();

      expect(remaining.hasListener, isFalse);
    });
  });
}
