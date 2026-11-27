import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/use_cases/clear_cache_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final imageRepository = MockImageRepository();
  final useCase = ClearCacheUseCase(imageRepository);

  test('clears the image cache.', () async {
    when(imageRepository.clearCache).thenAnswer((_) => Future<void>.value());

    await expectLater(useCase(), completes);
    verify(imageRepository.clearCache).called(1);
  });
}
