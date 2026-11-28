import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/repositories/launcher_repository.dart';
import 'package:url_launcher/url_launcher.dart';

final class UrlLauncherRepository implements LauncherRepository {
  const UrlLauncherRepository(this._loggerRepository);

  final LoggerRepository _loggerRepository;

  @override
  Future<void> openUri(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    _loggerRepository.logInfo('Opened URL: $uri');
  }
}
