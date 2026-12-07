import 'package:gift_box_satisfactory/domain/repositories/app_info_repository.dart';

class const LoadAppVersionUseCase(final AppInfoRepository _appInfoRepository) {
  String call() => _appInfoRepository.version;
}
