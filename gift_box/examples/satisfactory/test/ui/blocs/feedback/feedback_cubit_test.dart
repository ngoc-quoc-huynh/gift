import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/launcher_exception.dart';
import 'package:gift_box_satisfactory/ui/blocs/feedback/feedback_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final openUri = MockOpenUriUseCase();
  final uri = Uri.parse('https://example.com');

  tearDown(() => reset(openUri));

  test(
    'initial state is FeedbackInitial.',
    () => expect(FeedbackCubit(openUri).state, const FeedbackInitial()),
  );

  blocTest<FeedbackCubit, FeedbackState>(
    'openFeedback opens the uri.',
    setUp: () => when(() => openUri(uri)).thenAnswer((_) => Future.value()),
    build: () => FeedbackCubit(openUri),
    act: (cubit) => cubit.openFeedback(uri),
    expect: () => const [FeedbackOpenInProgress(), FeedbackInitial()],
    verify: (_) => verify(() => openUri(uri)).called(1),
  );

  blocTest<FeedbackCubit, FeedbackState>(
    'openFeedback emits FeedbackOpenOnFailure when no app can open the '
    'link.',
    setUp: () => when(() => openUri(uri)).thenThrow(const LauncherException()),
    build: () => FeedbackCubit(openUri),
    act: (cubit) => cubit.openFeedback(uri),
    expect: () => const [
      FeedbackOpenInProgress(),
      FeedbackOpenOnFailure(),
    ],
  );

  blocTest<FeedbackCubit, FeedbackState>(
    'openFeedback emits a repeated failure again.',
    setUp: () => when(() => openUri(uri)).thenThrow(const LauncherException()),
    build: () => FeedbackCubit(openUri),
    seed: () => const FeedbackOpenOnFailure(),
    act: (cubit) => cubit.openFeedback(uri),
    expect: () => const [
      FeedbackOpenInProgress(),
      FeedbackOpenOnFailure(),
    ],
  );

  test('openFeedback does not emit after the cubit is closed.', () async {
    final completer = Completer<void>();
    when(() => openUri(uri)).thenAnswer((_) => completer.future);
    final cubit = FeedbackCubit(openUri);

    final opening = cubit.openFeedback(uri);
    await cubit.close();
    completer.completeError(const LauncherException());

    await expectLater(opening, completes);
  });
}
