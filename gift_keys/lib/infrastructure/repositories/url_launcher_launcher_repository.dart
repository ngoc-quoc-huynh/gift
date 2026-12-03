import 'package:flutter/services.dart';
import 'package:gift_keys/domain/exceptions/launcher_exception.dart';
import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:url_launcher/url_launcher.dart';

final class const UrlLauncherLauncherRepository(
  final LoggerRepository _loggerRepository,
) implements LauncherRepository {
  @override
  Future<void> launchUri(Uri uri) async {
    // Path and query may hold user data, so only scheme and host are logged.
    final target = '${uri.scheme}://${uri.host}';
    try {
      if (!await launchUrl(uri, mode: .externalApplication)) {
        _loggerRepository.logWarning('No app could launch $target');
        throw const LauncherException();
      }
      _loggerRepository.logInfo('Launched $target');
    } on PlatformException catch (e, stackTrace) {
      _loggerRepository.logError(
        'Could not launch $target',
        error: e,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(const LauncherException(), stackTrace);
    }
  }
}
