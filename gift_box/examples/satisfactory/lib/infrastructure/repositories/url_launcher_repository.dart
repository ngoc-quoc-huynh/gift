import 'package:flutter/services.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/exceptions/launcher_exception.dart';
import 'package:gift_box_satisfactory/domain/repositories/launcher_repository.dart';
import 'package:url_launcher/url_launcher.dart';

final class UrlLauncherRepository implements LauncherRepository {
  const UrlLauncherRepository(this._loggerRepository);

  final LoggerRepository _loggerRepository;

  @override
  Future<void> openUri(Uri uri) async {
    try {
      final hasOpened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!hasOpened) {
        throw PlatformException(code: 'NOT_OPENED', message: 'No app found.');
      }
      _loggerRepository.logInfo('Opened URL: $uri');
    } on PlatformException catch (e, stackTrace) {
      _loggerRepository.logException(
        'Failed to open URL: $uri',
        exception: e,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(const LauncherException(), stackTrace);
    }
  }
}
