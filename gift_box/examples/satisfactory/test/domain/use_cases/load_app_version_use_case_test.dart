import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_app_version_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('returns the app version.', () {
    final appInfoRepository = MockAppInfoRepository();
    when(() => appInfoRepository.version).thenReturn('1.0.0');

    expect(LoadAppVersionUseCase(appInfoRepository).call(), '1.0.0');
  });
}
