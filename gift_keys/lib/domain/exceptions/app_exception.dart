import 'package:equatable/equatable.dart';

/// The base of expected failures, which cubits catch and turn into states.
///
/// Bugs are [Error]s instead and reach the handlers in `main.dart`.
abstract base class const AppException()
    extends Equatable
    implements Exception {
  @override
  List<Object?> get props => const [];
}
