import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _currency =
      NumberFormat.currency(locale: 'en_US', symbol: '\$');

  static String currency(double value) => _currency.format(value);

  static String date(DateTime date) => DateFormat.yMMMd().format(date);

  static String monthYear(int month, int year) =>
      DateFormat.yMMMM().format(DateTime(year, month));
}
