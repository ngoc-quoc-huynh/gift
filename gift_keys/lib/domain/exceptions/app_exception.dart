import 'package:equatable/equatable.dart';

abstract base class AppException extends Equatable implements Exception {
  const AppException();

  @override
  List<Object?> get props => const [];
}
