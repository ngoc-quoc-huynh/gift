import 'package:gift_box_satisfactory/domain/repositories/launcher_repository.dart';

class OpenUriUseCase {
  const OpenUriUseCase(this._launcherRepository);

  final LauncherRepository _launcherRepository;

  Future<void> call(Uri uri) => _launcherRepository.openUri(uri);
}
