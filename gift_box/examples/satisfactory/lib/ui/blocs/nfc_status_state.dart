part of 'nfc_status_cubit.dart';

@immutable
sealed class NfcStatusState extends Equatable {
  const NfcStatusState();

  @override
  List<Object?> get props => [];
}

final class NfcStatusLoadInProgress extends NfcStatusState {
  const NfcStatusLoadInProgress();
}

final class NfcStatusLoadOnSuccess extends NfcStatusState {
  const NfcStatusLoadOnSuccess({required this.isEnabled});

  final bool isEnabled;

  @override
  List<Object?> get props => [isEnabled];
}

final class NfcStatusLoadOnFailure extends NfcStatusState {
  const NfcStatusLoadOnFailure();
}
