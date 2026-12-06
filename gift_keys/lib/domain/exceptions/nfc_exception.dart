import 'package:gift_keys/domain/exceptions/app_exception.dart';

/// A lost tag, or a command that could not be sent to it.
final class const NfcConnectionException() extends AppException;

/// A failure of the NFC check or of tag discovery as a whole.
final class const NfcUnavailableException() extends AppException;
