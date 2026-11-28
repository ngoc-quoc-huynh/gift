part of 'nfc_discovery_bloc.dart';

@immutable
sealed class const NfcDiscoveryState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const NfcDiscoveryLoadInProgress() extends NfcDiscoveryState;

final class const NfcDiscoveryLoadOnFailure() extends NfcDiscoveryState;

final class const NfcDiscoveryConnectInProgress(
  final String aid,
  final String password,
) extends NfcDiscoveryState {
  @override
  List<Object?> get props => [aid, password];
}

final class const NfcDiscoveryConnectOnSuccess(super.aid, super.password)
    extends NfcDiscoveryConnectInProgress;

final class const NfcDiscoveryConnectOnFailure(super.aid, super.password)
    extends NfcDiscoveryConnectInProgress;
