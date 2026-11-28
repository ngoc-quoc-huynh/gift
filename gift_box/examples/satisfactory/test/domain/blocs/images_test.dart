import 'dart:math';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/blocs/images/bloc.dart';
import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final assetRepository = MockAssetRepository();
  const paths = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
  final shuffled = [...paths]..shuffle(Random(1));

  setUpAll(
    () => Injector.instance
      ..registerSingleton<AssetRepository>(assetRepository)
      ..registerSingleton<Random>(Random(1)),
  );

  tearDownAll(Injector.instance.reset);

  blocTest<ImagesBloc, ImagesState>(
    'emits the paths shuffled once.',
    setUp: () => when(
      assetRepository.loadImagePaths,
    ).thenAnswer((_) async => [...paths]),
    build: ImagesBloc.new,
    act: (bloc) => bloc.add(const ImagesInitializeEvent()),
    expect: () => [ImagesLoadOnSuccess(shuffled)],
    verify: (_) => expect(shuffled, isNot(paths)),
  );
}
