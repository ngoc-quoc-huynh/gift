part of 'nfc_discovery_bloc.dart';

@immutable
sealed class const NfcDiscoveryEvent();

sealed class const _NfcDiscoveryLifecycleEvent() extends NfcDiscoveryEvent;

/// A restart of discovery with new credentials; unchanged ones are ignored.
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
