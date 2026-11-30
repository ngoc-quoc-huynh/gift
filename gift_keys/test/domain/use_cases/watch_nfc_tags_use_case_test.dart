import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/use_cases/watch_nfc_tags_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final nfcRepository = MockNfcRepository();
  final useCase = WatchNfcTagsUseCase(nfcRepository);

  test('returns the repository tag stream.', () {
    final tags = Stream<void>.value(null);
    when(nfcRepository.watchTags).thenAnswer((_) => tags);

    expect(useCase(), same(tags));
  });
}
