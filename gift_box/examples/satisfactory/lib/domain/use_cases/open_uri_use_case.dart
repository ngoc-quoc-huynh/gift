import 'package:gift_box_satisfactory/domain/repositories/launcher_repository.dart';

class const OpenUriUseCase(final LauncherRepository _launcherRepository) {
  Future<void> call(Uri uri) => _launcherRepository.openUri(uri);
}
