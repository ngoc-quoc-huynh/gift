import 'package:equatable/equatable.dart';

abstract base class const AppException()
    extends Equatable
    implements Exception {
  @override
  List<Object?> get props => const [];
}
