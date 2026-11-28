part of 'nfc_status_cubit.dart';

@immutable
sealed class const NfcStatusState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const NfcStatusLoadInProgress() extends NfcStatusState;

final class const NfcStatusLoadOnSuccess({required final bool isEnabled})
    extends NfcStatusState {
  @override
  List<Object?> get props => [isEnabled];
}

final class const NfcStatusLoadOnFailure() extends NfcStatusState;
