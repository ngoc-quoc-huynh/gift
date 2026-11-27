import 'package:gift_keys/domain/repositories/app_info_repository.dart';
import 'package:package_info_plus/package_info_plus.dart';

final class PlatformAppInfoRepository implements AppInfoRepository {
  const PlatformAppInfoRepository(this._packageInfo);

  final PackageInfo _packageInfo;

  @override
  String get version => _packageInfo.version;
}
