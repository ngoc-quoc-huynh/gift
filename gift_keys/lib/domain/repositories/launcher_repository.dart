import 'package:gift_keys/domain/exceptions/launcher_exception.dart';

abstract interface class LauncherRepository {
  /// Opens [uri] in an external app.
  ///
  /// Throws [LauncherException] if no app can open [uri] or launching fails.
  Future<void> launchUri(Uri uri);
}
