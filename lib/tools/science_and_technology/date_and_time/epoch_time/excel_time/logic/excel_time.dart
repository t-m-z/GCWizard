// https://www.tippscout.de/excel-unix-timestamp-umwandeln.html
// https://learn.microsoft.com/de-de/office/troubleshoot/excel/wrongly-assumes-1900-is-leap-year

import 'package:gc_wizard/tools/science_and_technology/date_and_time/calendar/logic/calendar_constants.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/epoch_time/common/logic/epoch_time.dart';
import 'package:gc_wizard/utils/datetime_utils.dart';

class ExcelTimeOutput {
  final double ExcelTimeStamp;
  final DateTime GregorianDateTimeUTC;
  final String Error;

  ExcelTimeOutput({
    required this.ExcelTimeStamp,
    required this.GregorianDateTimeUTC,
    required this.Error,
  });
}

EpochTimeOutput DateTimeUTCToExcelTime(DateTime currentDateTimeUTC) {
  if (_invalidExcelDate(gregorianCalendarToJulianDayNumber(currentDateTimeUTC))) {
    return EpochTimeOutput(error: 'dates_calendar_excel_error', timeStamp: 0, gregorianDateTimeUTC: currentDateTimeUTC);
  }

  int year = currentDateTimeUTC.year;
  int month = currentDateTimeUTC.month;
  int day = currentDateTimeUTC.day;
  int hour = currentDateTimeUTC.hour;
  int minute = currentDateTimeUTC.minute;
  int second = currentDateTimeUTC.second;

  double excelTimestampFrac = (hour * 60 * 60 + minute * 60 + second) / 86400;
  // Excel counts the fictitious 1900-02-29 as day 60, so later dates are one day ahead.
  final date = DateTime.utc(year, month, day);
  int excelTimestampInt = date.difference(DateTime.utc(1899, 12, 31)).inDays;
  if (!date.isBefore(DateTime.utc(1900, 3, 1))) excelTimestampInt++;

  return EpochTimeOutput(
      timeStamp: excelTimestampInt + excelTimestampFrac, gregorianDateTimeUTC: currentDateTimeUTC, error: '');
}

EpochTimeOutput ExcelTimeToDateTimeUTC(Object excelTimestamp) {
  // Rounded to the nearest second, because most seconds have no exact double value as fraction of a day.
  final seconds = ((excelTimestamp as double) * 86400).round();
  final days = seconds ~/ 86400;
  final date = DateTime.utc(1899, 12, 31).add(Duration(seconds: seconds));

  return EpochTimeOutput(
      // day 60 is the fictitious 1900-02-29, shown on the base of 1900-03-01
      gregorianDateTimeUTC: days > 60 ? date.subtract(const Duration(days: 1)) : date,
      timeStamp: excelTimestamp,
      error: days == 60 ? 'EXCEL_BUG' : '');
}

bool _invalidExcelDate(double jd) {
  if (jd < JD_EXCEL_START) return true;
  return false;
}
