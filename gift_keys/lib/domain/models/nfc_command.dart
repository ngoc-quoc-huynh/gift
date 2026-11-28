import 'package:equatable/equatable.dart';

sealed class const NfcCommand(final String data) extends Equatable {
  @override
  List<Object?> get props => [data];
}

final class const SelectAidCommand(super.data) extends NfcCommand;

final class const VerifyPinCommand(super.data) extends NfcCommand;
