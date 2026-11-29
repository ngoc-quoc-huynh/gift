part of 'nfc_discovery_bloc.dart';

sealed class const NfcDiscoveryState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const NfcDiscoveryLoadInProgress() extends NfcDiscoveryState;

final class const NfcDiscoveryLoadOnFailure() extends NfcDiscoveryState;

final class const NfcDiscoveryConnectInProgress() extends NfcDiscoveryState;

final class const NfcDiscoveryConnectOnSuccess() extends NfcDiscoveryState;

final class const NfcDiscoveryConnectOnFailure() extends NfcDiscoveryState;

final class const NfcDiscoveryConnectInterrupted() extends NfcDiscoveryState;
