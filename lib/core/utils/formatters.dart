import 'package:intl/intl.dart';

abstract final class AppFormat {
  static final _date = DateFormat('MMM d, y');
  static final _dateTime = DateFormat('MMM d, y h:mm a');

  static String date(DateTime value) => _date.format(value);
  static String dateTime(DateTime value) => _dateTime.format(value);
  static String points(int value) => '$value pts';

  /// `+5 pts` / `-43 pts`.
  static String signedPoints(int value) =>
      value >= 0 ? '+$value pts' : '-${value.abs()} pts';

  static String greeting(DateTime now) {
    if (now.hour < 12) return 'Good morning';
    if (now.hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
