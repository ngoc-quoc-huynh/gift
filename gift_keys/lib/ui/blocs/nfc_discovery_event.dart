part of 'nfc_discovery_bloc.dart';

@immutable
sealed class const NfcDiscoveryEvent();

final class const NfcDiscoveryInitializeEvent({
  required final String aid,
  required final String password,
}) extends NfcDiscoveryEvent;

final class const NfcDiscoverySendCommandEvent() extends NfcDiscoveryEvent;

final class const NfcDiscoveryPauseEvent() extends NfcDiscoveryEvent;

final class const NfcDiscoveryResumeEvent() extends NfcDiscoveryEvent;

final class const NfcDiscoveryFailEvent() extends NfcDiscoveryEvent;
