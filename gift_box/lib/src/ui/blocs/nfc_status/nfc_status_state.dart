part of 'nfc_status_cubit.dart';

/// What is known about NFC on this phone.
sealed class const NfcStatusState() extends Equatable {
  @override
  List<Object?> get props => [];
}

/// NFC has not been checked yet.
final class const NfcStatusLoadInProgress() extends NfcStatusState;

/// NFC is turned on or off.
final class const NfcStatusLoadOnSuccess({required final bool isEnabled})
    extends NfcStatusState {
  @override
  List<Object?> get props => [isEnabled];
}

/// The phone cannot tell whether NFC is on.
final class const NfcStatusLoadOnFailure() extends NfcStatusState;

/// The phone could not open its NFC settings.
final class const NfcSettingsOpenOnFailure() extends NfcStatusState;
