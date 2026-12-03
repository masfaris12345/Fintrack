import 'package:intl/intl.dart';
import 'package:fintrack/core/constants/app_constants.dart';

class Formatters {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: AppConstants.locale,
    symbol: '${AppConstants.currencySymbol} ',
    decimalDigits: 0,
  );

  static final DateFormat _date = DateFormat('dd MMM yyyy', 'id_ID');
  static final DateFormat _dateShort = DateFormat('dd/MM/yyyy');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy', 'id_ID');
  static final DateFormat _csvDate = DateFormat('yyyy-MM-dd');

  static String currency(num value) => _currency.format(value);
  static String date(DateTime value) => _date.format(value);
  static String dateShort(DateTime value) => _dateShort.format(value);
  static String monthYear(DateTime value) => _monthYear.format(value);
  static String csvDate(DateTime value) => _csvDate.format(value);

  static String compactCurrency(num value) {
    final abs = value.abs();
    final sign = value < 0 ? '-' : '';
    if (abs >= 1000000000) {
      return '$sign${AppConstants.currencySymbol} ${(abs / 1000000000).toStringAsFixed(1)}M';
    }
    if (abs >= 1000000) {
      return '$sign${AppConstants.currencySymbol} ${(abs / 1000000).toStringAsFixed(1)}Jt';
    }
    if (abs >= 1000) {
      return '$sign${AppConstants.currencySymbol} ${(abs / 1000).toStringAsFixed(0)}Rb';
    }
    return currency(value);
  }
}
