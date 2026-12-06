import 'package:equatable/equatable.dart';

/// A command for the gift box, sent as an ISO/IEC 7816-4 APDU.
sealed class const NfcCommand(final String data) extends Equatable {
  @override
  List<Object?> get props => [data];

  /// Keeps APDU payloads such as the PIN out of logs and test output.
  @override
  bool get stringify => false;
}

/// A SELECT by AID; [data] is the AID as hex.
final class const SelectAidCommand(super.data) extends NfcCommand;

/// A VERIFY of the PIN; [data] is the plain PIN.
final class const VerifyPinCommand(super.data) extends NfcCommand;
