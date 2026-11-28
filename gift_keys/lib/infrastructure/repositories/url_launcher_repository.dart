import 'package:flutter/services.dart';
import 'package:gift_keys/domain/exceptions/launcher_exception.dart';
import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:url_launcher/url_launcher.dart';

final class const UrlLauncherRepository(
  final LoggerRepository _loggerRepository,
) implements LauncherRepository {
  @override
  Future<void> launchUri(Uri uri) async {
    try {
      if (!await launchUrl(uri, mode: .externalApplication)) {
        _loggerRepository.logWarning('No app could launch $uri');
        throw const LauncherException();
      }
      _loggerRepository.logInfo('Launched $uri');
    } on PlatformException catch (e, stackTrace) {
      _loggerRepository.logError(
        'Could not launch $uri',
        error: e,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(const LauncherException(), stackTrace);
    }
  }
}
