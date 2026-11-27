import 'package:gift_keys/domain/exceptions/app_exception.dart';

final class KeyStorageException extends AppException {
  const KeyStorageException();
}

final class KeyNotFoundException extends AppException {
  const KeyNotFoundException();
}
