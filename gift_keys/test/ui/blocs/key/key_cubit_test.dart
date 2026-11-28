import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final loadKey = MockLoadKeyUseCase();
  final giftKey = GiftKey(
    id: 1,
    name: 'Name',
    birthday: .utc(2025),
    aid: 'F000000001',
    password: '1234',
  );

  tearDown(() => reset(loadKey));

  test(
    'initial state is KeyLoadInProgress.',
    () => expect(KeyCubit(loadKey).state, const KeyLoadInProgress()),
  );

  group('load', () {
    blocTest<KeyCubit, KeyState>(
      'emits KeyLoadOnSuccess.',
      setUp: () => when(() => loadKey(1)).thenAnswer((_) async => giftKey),
      build: () => KeyCubit(loadKey),
      act: (cubit) => cubit.load(1),
      expect: () => [const KeyLoadInProgress(), KeyLoadOnSuccess(giftKey)],
    );

    blocTest<KeyCubit, KeyState>(
      'emits KeyLoadOnFailure when the key cannot be loaded.',
      setUp: () =>
          when(() => loadKey(1)).thenThrow(const KeyNotFoundException()),
      build: () => KeyCubit(loadKey),
      act: (cubit) => cubit.load(1),
      expect: () => const [KeyLoadInProgress(), KeyLoadOnFailure()],
    );
  });
}
