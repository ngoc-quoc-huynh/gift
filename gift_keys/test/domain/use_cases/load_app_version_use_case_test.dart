import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/use_cases/load_app_version_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final appInfoRepository = MockAppInfoRepository();
  final useCase = LoadAppVersionUseCase(appInfoRepository);

  test('returns the app version.', () {
    when(() => appInfoRepository.version).thenReturn('1.0.0');

    expect(useCase(), '1.0.0');
  });
}
