import 'package:gift_box_satisfactory/domain/repositories/app_info_repository.dart';
import 'package:package_info_plus/package_info_plus.dart';

final class const PackageInfoAppInfoRepository(final PackageInfo _packageInfo)
    implements AppInfoRepository {
  @override
  String get version => _packageInfo.version;
}
