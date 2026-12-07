import 'package:flutter/services.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/exceptions/launcher_exception.dart';
import 'package:gift_box_satisfactory/domain/repositories/launcher_repository.dart';
import 'package:url_launcher/url_launcher.dart';

final class const UrlLauncherRepository(
  final LoggerRepository _loggerRepository,
) implements LauncherRepository {
  @override
  Future<void> openUri(Uri uri) async {
    try {
      final hasOpened = await launchUrl(
        uri,
        mode: .externalApplication,
      );
      if (!hasOpened) {
        throw PlatformException(code: 'NOT_OPENED', message: 'No app found.');
      }
      _loggerRepository.logInfo('Opened URL: $uri');
    } on PlatformException catch (e, stackTrace) {
      _loggerRepository.logError(
        'Failed to open URL: $uri',
        error: e,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(const LauncherException(), stackTrace);
    }
  }
}
