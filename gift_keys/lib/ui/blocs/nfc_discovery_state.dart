part of 'nfc_discovery_bloc.dart';

@immutable
sealed class const NfcDiscoveryState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const NfcDiscoveryLoadInProgress() extends NfcDiscoveryState;

final class const NfcDiscoveryLoadOnFailure() extends NfcDiscoveryState;

final class const NfcDiscoveryConnectInProgress({
  required final String aid,
  required final String password,
}) extends NfcDiscoveryState {
  @override
  List<Object?> get props => [aid, password];
}

final class const NfcDiscoveryConnectOnSuccess({
  required super.aid,
  required super.password,
}) extends NfcDiscoveryConnectInProgress;

final class const NfcDiscoveryConnectOnFailure({
  required super.aid,
  required super.password,
}) extends NfcDiscoveryConnectInProgress;
