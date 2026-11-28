import 'package:gift_box/domain.dart';

/// Reading or writing purchases failed.
final class ShopStorageException extends AppException {
  const ShopStorageException();
}

/// No shop item has this id.
final class ShopItemNotFoundException extends AppException {
  const ShopItemNotFoundException();
}
