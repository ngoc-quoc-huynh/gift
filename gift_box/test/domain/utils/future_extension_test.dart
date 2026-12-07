import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';

void main() {
  test('unawaited does not hide errors.', () async {
    final errors = <Object>[];

    await runZonedGuarded(
      () async {
        Future<void>.error(StateError('bug')).unawaited();
        await pumpEventQueue();
      },
      (error, _) => errors.add(error),
    );

    expect(errors, [isA<StateError>()]);
  });
}
