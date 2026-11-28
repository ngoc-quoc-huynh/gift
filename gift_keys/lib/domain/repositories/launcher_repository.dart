import 'package:gift_keys/domain/exceptions/launcher_exception.dart';

abstract interface class LauncherRepository {
  /// Throws a [LauncherException] when no app can open [uri].
  Future<void> launchUri(Uri uri);
}
