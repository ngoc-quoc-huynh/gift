import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/infrastructure/repositories/package_info_app_info_repository.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  test('version returns the package version.', () {
    final repository = PackageInfoAppInfoRepository(
      PackageInfo(
        appName: 'Gift Keys',
        packageName: 'app',
        version: '1.2.3',
        buildNumber: '4',
      ),
    );

    expect(repository.version, '1.2.3');
  });
}
