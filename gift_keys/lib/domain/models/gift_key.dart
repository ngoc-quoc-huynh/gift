import 'dart:convert';

import 'package:equatable/equatable.dart';

final class const GiftKey({
  required final int id,
  required final String name,
  required final DateTime birthday,
  required final String aid,
  required final String password,
}) extends Equatable {
  static final _hex = RegExp(r'^[0-9A-Fa-f]+$');

  /// Whether [aid] contains only hexadecimal characters.
  static bool isHexAid(String aid) => _hex.hasMatch(aid);

  /// Whether [aid] encodes 5 to 16 bytes, the AID length ISO/IEC 7816-4
  /// allows.
  static bool hasValidAidLength(String aid) =>
      aid.length.isEven && aid.length >= 10 && aid.length <= 32;

  static bool isPasswordTooShort(String password) => password.length < 4;

  /// Whether [password] is too long for a VERIFY APDU, whose 255 data bytes
  /// hold the hex of its UTF-8 bytes.
  static bool isPasswordTooLong(String password) =>
      utf8.encode(password).length > 127;

  @override
  List<Object?> get props => [id, name, birthday, aid, password];

  /// Keeps [aid] and [password] out of logs and test output.
  @override
  bool get stringify => false;
}
