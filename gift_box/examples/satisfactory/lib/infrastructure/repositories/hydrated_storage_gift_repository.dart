import 'dart:io';

import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/exceptions/gift_exception.dart';
import 'package:gift_box_satisfactory/domain/repositories/gift_repository.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

final class const HydratedStorageGiftRepository(
  final Storage _storage,
  final LoggerRepository _loggerRepository,
) implements GiftRepository {
  // Changing the key or field loses whether the gift was opened.
  static const _key = 'hydrated_value.has_opened_gift';
  static const _field = 'has_opened_gift';

  @override
  Future<bool> isOpened() async => switch (_storage.read(_key)) {
    {_field: true} => true,
    _ => false,
  };

  @override
  Future<void> markOpened() async {
    try {
      await _storage.write(_key, {_field: true});
    } on FileSystemException catch (e, stackTrace) {
      _fail('Failed to save that the gift is opened.', e, stackTrace);
    }
  }

  Never _fail(String message, Exception e, StackTrace stackTrace) {
    _loggerRepository.logError(
      message,
      error: e,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(const GiftStorageException(), stackTrace);
  }
}
