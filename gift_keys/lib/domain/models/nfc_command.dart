import 'package:equatable/equatable.dart';

sealed class const NfcCommand(final String data) extends Equatable {
  @override
  List<Object?> get props => [data];

  /// Keeps APDU payloads such as the PIN out of logs and test output.
  @override
  bool get stringify => false;
}

final class const SelectAidCommand(super.data) extends NfcCommand;

final class const VerifyPinCommand(super.data) extends NfcCommand;
