import 'package:equatable/equatable.dart';

/// The base of expected failures, which callers catch and turn into states.
///
/// Bugs are [Error]s instead and reach the app's error handlers.
abstract base class AppException extends Equatable implements Exception {
  const AppException();

  @override
  List<Object?> get props => const [];
}
