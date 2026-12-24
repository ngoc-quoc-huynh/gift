/// The result of an NFC event during card emulation.
enum NfcStatus {
  /// The card rejected the command, application ID (AID), or PIN.
  error,

  /// The event neither accepted nor rejected a key.
  idle,

  /// The reader supplied the correct PIN.
  success,
}
