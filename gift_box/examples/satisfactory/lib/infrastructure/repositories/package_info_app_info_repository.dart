import 'package:gift_box_satisfactory/domain/repositories/app_info_repository.dart';
import 'package:package_info_plus/package_info_plus.dart';

final class PackageInfoAppInfoRepository implements AppInfoRepository {
  const PackageInfoAppInfoRepository(this._packageInfo);

  final PackageInfo _packageInfo;

  @override
  String get version => _packageInfo.version;
}
