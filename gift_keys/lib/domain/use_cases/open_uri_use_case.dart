import 'package:gift_keys/domain/repositories/launcher_repository.dart';

class const OpenUriUseCase(final LauncherRepository _launcherRepository) {
  Future<void> call(Uri uri) => _launcherRepository.launchUri(uri);
}
