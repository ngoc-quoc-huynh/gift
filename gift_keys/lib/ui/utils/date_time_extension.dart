import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:intl/intl.dart';

extension DateTimeExtension on DateTime {
  String formatDate(AppLocale locale) => DateFormat(switch (locale) {
    .de => 'dd.MM.yyyy',
    .en => 'MM/dd/yyyy',
  }).format(this);
}
