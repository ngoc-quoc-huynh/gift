import 'package:gift_box/domain.dart';

/// Reading or writing purchases failed.
final class const ShopStorageException() extends AppException;

/// No shop item has this id.
final class const ShopItemNotFoundException() extends AppException;
