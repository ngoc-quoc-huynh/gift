import 'dart:async';
import 'dart:math';

import 'package:get_it/get_it.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/interfaces/native.dart';
import 'package:gift_box_satisfactory/domain/interfaces/shop.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:just_audio/just_audio.dart';
import 'package:package_info_plus/package_info_plus.dart';

extension GetItExtension on GetIt {
  AudioPlayer get audioPlayer => get<AudioPlayer>();

  ShopApi get shopApi => get<ShopApi>();

  DateTime get birthday => get<DateTime>(instanceName: 'birthday');

  LoggerRepository get loggerRepository => get<LoggerRepository>();

  NativeApi get nativeApi => get<NativeApi>();

  NfcRepository get nfcRepository => get<NfcRepository>();

  PackageInfo get packageInfo => get<PackageInfo>();

  Random get random => get<Random>();

  Timer periodicTimer(Duration duration, void Function(Timer timer) callback) =>
      get(param1: duration, param2: callback);

  Translations get translations => get<Translations>();
}
