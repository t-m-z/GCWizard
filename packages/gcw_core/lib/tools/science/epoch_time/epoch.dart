/// Rechnen mit Unix-Zeit und Excel-Zeit (Datumssystem 1900). Alle Zeitpunkte
/// sind UTC.
///
/// https://learn.microsoft.com/office/troubleshoot/excel/wrongly-assumes-1900-is-leap-year
library;

const int _secondsPerDay = 86400;

/// Größte Zeitstempel, wie in der alten App.
const int maxUnixTime = 864000000000;
const double maxExcelTime = 100000000;

final _unixStart = DateTime.utc(1970);
final _excelStart = DateTime.utc(1900);

/// Tag 0 der Zählung. Excel hält 1900 für ein Schaltjahr und zählt den
/// 29.02.1900 als Tag 60 mit. Ab dem 01.03.1900 liegt der Nullpunkt darum
/// einen Tag früher.
final _excelZero = DateTime.utc(1899, 12, 31);
final _excelZeroAfterLeapDay = DateTime.utc(1899, 12, 30);
final _afterLeapDay = DateTime.utc(1900, 3);

/// Sekunden seit 1970; `null` vor 1970.
int? unixTimeOf(DateTime utc) =>
    utc.isBefore(_unixStart) ? null : utc.difference(_unixStart).inSeconds;

DateTime dateOfUnixTime(int seconds) =>
    _unixStart.add(Duration(seconds: seconds));

/// Excel-Zeit als Text; `null` vor 1900. Ein ganzer Tag steht ohne `.0`, damit
/// App und Web dasselbe zeigen.
String? excelTimeOf(DateTime utc) {
  if (utc.isBefore(_excelStart)) return null;
  final zero = utc.isBefore(_afterLeapDay)
      ? _excelZero
      : _excelZeroAfterLeapDay;
  final seconds = utc.difference(zero).inSeconds;
  return seconds % _secondsPerDay == 0
      ? '${seconds ~/ _secondsPerDay}'
      : '${seconds / _secondsPerDay}';
}

/// Zeitpunkt zu einer Excel-Zeit, auf die Sekunde gerundet wie in Excel.
/// [leapDay]: Er liegt am 29.02.1900, den es nur in Excel gibt; [utc] ist dann
/// der Tag danach mit der richtigen Uhrzeit.
({DateTime utc, bool leapDay}) dateOfExcelTime(double serial) {
  final seconds = (serial * _secondsPerDay).round();
  final day = seconds ~/ _secondsPerDay;
  return (
    utc: (day <= 60 ? _excelZero : _excelZeroAfterLeapDay).add(
      Duration(seconds: seconds),
    ),
    leapDay: day == 60,
  );
}
