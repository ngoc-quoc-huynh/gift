import 'package:gift_keys/domain/exceptions/launcher_exception.dart';

abstract interface class LauncherRepository {
  /// Throws a [LauncherException] when [uri] cannot be launched.
  Future<void> launchUri(Uri uri);
}
