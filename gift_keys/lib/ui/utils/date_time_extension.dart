import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:intl/intl.dart';

extension DateTimeExtension on DateTime {
  String formatDate(AppLocale locale) => DateFormat(switch (locale) {
    AppLocale.de => 'dd.MM.yyyy',
    AppLocale.en => 'MM/dd/yyyy',
  }).format(this);
}
