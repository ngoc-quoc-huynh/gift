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
    // Path and query may hold user data, so only scheme and host are logged.
    final target = '${uri.scheme}://${uri.host}';
    try {
      if (!await launchUrl(uri, mode: .externalApplication)) {
        _loggerRepository.logWarning('No app could open $target');
        throw const LauncherException();
      }
      _loggerRepository.logInfo('Opened $target');
    } on PlatformException catch (e, stackTrace) {
      _loggerRepository.logError(
        'Could not open $target',
        error: e,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(const LauncherException(), stackTrace);
    }
  }
}
