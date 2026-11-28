import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  const aid = 'F000000001';
  const pin = '1234';
  final nfcRepository = MockNfcRepository();

  setUpAll(
    () => Injector.instance
      ..registerSingleton<NfcRepository>(nfcRepository)
      ..registerSingleton<Translations>(AppLocale.en.buildSync()),
  );

  tearDownAll(Injector.instance.reset);

  when(
    () => nfcRepository.startEmulation(aid: aid, pin: pin),
  ).thenAnswer((_) => const Stream<NfcStatus>.empty());

  // TODO: Currently no possible to test due to this issue: https://github.com/rive-app/rive-flutter/issues/354
}
