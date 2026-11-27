import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:url_launcher/url_launcher.dart';

final class UrlLauncherRepository implements LauncherRepository {
  const UrlLauncherRepository(this._loggerRepository);

  final LoggerRepository _loggerRepository;

  @override
  Future<void> launchUri(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    _loggerRepository.logInfo('Launched $uri');
  }
}
