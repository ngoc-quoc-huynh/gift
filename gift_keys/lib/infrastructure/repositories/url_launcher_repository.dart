import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:url_launcher/url_launcher.dart';

final class const UrlLauncherRepository(
  final LoggerRepository _loggerRepository,
) implements LauncherRepository {
  @override
  Future<void> launchUri(Uri uri) async {
    await launchUrl(uri, mode: .externalApplication);
    _loggerRepository.logInfo('Launched $uri');
  }
}
