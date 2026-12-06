import 'package:gift_keys/domain/exceptions/app_exception.dart';

/// A failure to pick an image or to compress the picked one.
final class const ImagePickException() extends AppException;

final class const ImageStorageException() extends AppException;
