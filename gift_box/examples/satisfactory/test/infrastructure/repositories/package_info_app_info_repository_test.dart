import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/package_info_app_info_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('version returns the package version.', () {
    final packageInfo = MockPackageInfo();
    when(() => packageInfo.version).thenReturn('1.2.3');

    expect(PackageInfoAppInfoRepository(packageInfo).version, '1.2.3');
  });
}
