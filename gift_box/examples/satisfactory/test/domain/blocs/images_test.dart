import 'dart:math';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/blocs/images/bloc.dart';
import 'package:gift_box_satisfactory/domain/interfaces/native.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final nativeApi = MockNativeApi();
  const paths = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
  final shuffled = [...paths]..shuffle(Random(1));

  setUpAll(
    () => Injector.instance
      ..registerSingleton<NativeApi>(nativeApi)
      ..registerSingleton<Random>(Random(1)),
  );

  tearDownAll(Injector.instance.reset);

  blocTest<ImagesBloc, ImagesState>(
    'emits the paths shuffled once.',
    setUp: () =>
        when(nativeApi.loadImagePaths).thenAnswer((_) async => [...paths]),
    build: ImagesBloc.new,
    act: (bloc) => bloc.add(const ImagesInitializeEvent()),
    expect: () => [ImagesLoadOnSuccess(shuffled)],
    verify: (_) => expect(shuffled, isNot(paths)),
  );
}
