part of 'nfc_discovery_bloc.dart';

@immutable
sealed class const NfcDiscoveryEvent();

sealed class const _NfcDiscoveryLifecycleEvent() extends NfcDiscoveryEvent;

/// Restarts discovery with new credentials and ignores unchanged ones.
final class const NfcDiscoveryInitializeEvent({
  required final String aid,
  required final String password,
}) extends _NfcDiscoveryLifecycleEvent;

final class const NfcDiscoverySendCommandEvent() extends NfcDiscoveryEvent;

final class const NfcDiscoveryPauseEvent() extends _NfcDiscoveryLifecycleEvent;

final class const NfcDiscoveryResumeEvent() extends _NfcDiscoveryLifecycleEvent;

final class const NfcDiscoveryFailEvent() extends _NfcDiscoveryLifecycleEvent;

final class const NfcDiscoveryInterruptEvent()
    extends _NfcDiscoveryLifecycleEvent;
