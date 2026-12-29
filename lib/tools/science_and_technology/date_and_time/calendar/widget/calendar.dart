import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/application/i18n/logic/app_localizations.dart';
import 'package:gc_wizard/application/theme/theme.dart';
import 'package:gc_wizard/common_widgets/dropdowns/gcw_dropdown.dart';
import 'package:gc_wizard/common_widgets/gcw_custom_date_picker.dart';
import 'package:gc_wizard/common_widgets/gcw_date_picker.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_columned_multiline_output.dart';
import 'package:gc_wizard/common_widgets/outputs/gcw_default_output.dart';
import 'package:gc_wizard/common_widgets/spinners/gcw_double_spinner.dart';
import 'package:gc_wizard/common_widgets/spinners/gcw_integer_spinner.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/calendar/logic/calendar.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/calendar/logic/calendar_constants.dart';
import 'package:gc_wizard/tools/science_and_technology/date_and_time/calendar/widget/calendar_i18n.dart';
import 'package:gc_wizard/tools/science_and_technology/maya_calendar/logic/maya_calendar.dart';
import 'package:gc_wizard/utils/datetime_utils.dart';
import 'package:gc_wizard/utils/ui_dependent_utils/common_widget_utils.dart';
import 'package:intl/intl.dart';

class Calendar extends StatefulWidget {
  const Calendar({super.key});

  @override
  _CalendarState createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  CalendarSystem _currentCalendarSystem = CalendarSystem.JULIANDATE;
  double _currentJulianDate = gregorianCalendarToJulianDayNumber(DateTime.now());
  CustomCalendarDate _currentCalendarDate = CustomCalendarDate(
      year: DateTime.now().year,
      month: DateTime.now().month,
      day: DateTime.now().day);

  int _currentTimeStamp = 0;
  bool excelBug = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GCWDropDown<CalendarSystem>(
          value: _currentCalendarSystem,
          onChanged: (value) {
            setState(() {
              _currentCalendarSystem = value;
              _limitCalendarDate();
            });
          },
          items: CALENDAR_SYSTEM.entries.map((system) {
            return GCWDropDownMenuItem(
              value: system.key,
              child: i18n(context, system.value),
            );
          }).toList(),
        ),
        if (_currentCalendarSystem == CalendarSystem.JULIANDATE ||
            _currentCalendarSystem == CalendarSystem.MODIFIEDJULIANDATE)
          GCWDoubleSpinner(
              value: _currentJulianDate,
              numberDecimalDigits: 2,
              min: MIN_JD,
              max: MAX_JD,
              onChanged: (value) {
                setState(() {
                  _currentJulianDate = value;
                });
              }),
        if (_currentCalendarSystem == CalendarSystem.UNIXTIMESTAMP)
          GCWIntegerSpinner(
              value: _currentTimeStamp,
              min: 1,
              max:
                  864000000000, //max days in seconds according to DateTime https://stackoverflow.com/questions/67144785/flutter-dart-datetime-max-min-value
              onChanged: (value) {
                setState(() {
                  _currentTimeStamp = value;
                });
              }),
        if (_currentCalendarSystem == CalendarSystem.EXCELTIMESTAMP)
          GCWIntegerSpinner(
              value: _currentTimeStamp,
              min: 1,
              max:
                  100000000, //max days according to DateTime https://stackoverflow.com/questions/67144785/flutter-dart-datetime-max-min-value
              onChanged: (value) {
                setState(() {
                  _currentTimeStamp = value;
                  excelBug = (_currentTimeStamp == 60);
                });
              }),
        if (_currentCalendarSystem == CalendarSystem.JULIANCALENDAR ||
            _currentCalendarSystem == CalendarSystem.GREGORIANCALENDAR)
          GCWDatePicker(
            date: DateTime(_currentCalendarDate.year,
                _currentCalendarDate.month, _currentCalendarDate.day),
            onChanged: (value) {
              setState(() {
                _currentCalendarDate = CustomCalendarDate(
                    year: value.year, month: value.month, day: value.day);
              });
            },
          ),
        if (_currentCalendarSystem == CalendarSystem.ISLAMICCALENDAR ||
            _currentCalendarSystem == CalendarSystem.COPTICCALENDAR ||
            _currentCalendarSystem == CalendarSystem.POTRZEBIECALENDAR ||
            _currentCalendarSystem == CalendarSystem.HEBREWCALENDAR ||
            _currentCalendarSystem == CalendarSystem.PERSIANYAZDEGARDCALENDAR)
          GCWCustomDatePicker(
            date: _currentCalendarDate,
            type: _currentCalendarSystem,
            onChanged: (value) {
              setState(() {
                _currentCalendarDate = value;
              });
            },
          ),
        _buildOutput()
      ],
    );
  }

  // the calendars have different numbers of months and days
  void _limitCalendarDate() {
    var months = monthNames(_currentCalendarSystem, _currentCalendarDate.year).length;
    if (months == 0) months = 12;
    var days = _currentCalendarSystem == CalendarSystem.POTRZEBIECALENDAR ? 10 : 31;
    _currentCalendarDate = CustomCalendarDate(
        year: _currentCalendarDate.year,
        month: min(_currentCalendarDate.month, months),
        day: min(_currentCalendarDate.day, days));
  }

  Widget _buildOutput() {
    Widget outputWidget;
    if (excelBug) {
      outputWidget = Column(children: <Widget>[
        GCWDefaultOutput(child: i18n(context, 'excel_time_bug')),
        _buildUrl('excel_time_bug_url')
      ]);
    } else {
      double jd = 0.0;
      var output = <String, Object?>{};

      switch (_currentCalendarSystem) {
        case CalendarSystem.MODIFIEDJULIANDATE:
          jd = ModifedJulianDateToJulianDate(_currentJulianDate);
          output['dates_weekday_title'] = i18n(context, WEEKDAY[Weekday(jd)]!);
          break;
        case CalendarSystem.JULIANDATE:
          jd = _currentJulianDate;
          output['dates_weekday_title'] = i18n(context, WEEKDAY[Weekday(jd)]!);
          break;
        case CalendarSystem.GREGORIANCALENDAR:
          jd = gregorianCalendarToJulianDayNumber(DateTime(_currentCalendarDate.year,
              _currentCalendarDate.month, _currentCalendarDate.day));
          output['dates_weekday_title'] = i18n(context, WEEKDAY[Weekday(jd)]!);
          break;
        case CalendarSystem.JULIANCALENDAR:
          jd = julianCalendarToJulianDayNumber(DateTime(_currentCalendarDate.year,
              _currentCalendarDate.month, _currentCalendarDate.day));
          output['dates_weekday_title'] = i18n(context, WEEKDAY[Weekday(jd)]!);
          break;
        case CalendarSystem.ISLAMICCALENDAR:
          jd = IslamicCalendarToJulianDate(_currentCalendarDate);
          output['dates_weekday_title'] = WEEKDAY_ISLAMIC[Weekday(jd)];
          break;
        case CalendarSystem.PERSIANYAZDEGARDCALENDAR:
          jd = PersianYazdegardCalendarToJulianDate(_currentCalendarDate);
          output['dates_weekday_title'] = WEEKDAY_PERSIAN[Weekday(jd)];
          break;
        case CalendarSystem.HEBREWCALENDAR:
          jd = HebrewCalendarToJulianDate(_currentCalendarDate);
          output['dates_weekday_title'] = WEEKDAY_HEBREW[Weekday(jd)];
          break;
        case CalendarSystem.COPTICCALENDAR:
          jd = CopticCalendarToJulianDate(_currentCalendarDate);
          output['dates_weekday_title'] = i18n(context, WEEKDAY[Weekday(jd)]!);
          break;
        case CalendarSystem.POTRZEBIECALENDAR:
          jd = PotrzebieCalendarToJulianDate(DateTime(_currentCalendarDate.year,
              _currentCalendarDate.month, _currentCalendarDate.day));
          output['dates_weekday_title'] = i18n(context, WEEKDAY[Weekday(jd)]!);
          break;
        case CalendarSystem.UNIXTIMESTAMP:
          jd = UnixTimestampToJulianDate(_currentTimeStamp);
          output['dates_weekday_title'] = i18n(context, WEEKDAY[Weekday(jd)]!);
          break;
        case CalendarSystem.EXCELTIMESTAMP:
          jd = ExcelTimestampToJulianDate(_currentTimeStamp);
          output['dates_weekday_title'] = i18n(context, WEEKDAY[Weekday(jd)]!);
          break;
        default:
          return Container();
      }

      if (jd < 0) {
        output['dates_calendar_title'] = i18n(context, 'dates_calendar_error');
      } else {
        output['dates_calendar_system_juliandate'] = (jd + 0.5).floor();

        output['dates_calendar_system_modifiedjuliandate'] =
            JulianDateToModifedJulianDate(jd);

        (_currentCalendarSystem != CalendarSystem.JULIANCALENDAR)
            ? output['dates_calendar_system_juliancalendar'] =
                _DateOutputToString(context, julianDayNumberToJulianCalendar(jd),
                    CalendarSystem.JULIANCALENDAR)
            : null;

        (_currentCalendarSystem != CalendarSystem.GREGORIANCALENDAR)
            ? output['dates_calendar_system_gregoriancalendar'] =
                _DateOutputToString(context, julianDayNumberToGregorianCalendar(jd),
                    CalendarSystem.GREGORIANCALENDAR)
            : null;

        (_currentCalendarSystem != CalendarSystem.ISLAMICCALENDAR)
            ? output['dates_calendar_system_islamiccalendar'] =
                _customDateToString(
                    JulianDateToIslamicCalendar(jd),
                    CalendarSystem.ISLAMICCALENDAR)
            : null;

        (_currentCalendarSystem != CalendarSystem.HEBREWCALENDAR)
            ? output['dates_calendar_system_hebrewcalendar'] =
                _HebrewDateToString(JulianDateToHebrewCalendar(jd))
            : null;

        (_currentCalendarSystem != CalendarSystem.PERSIANYAZDEGARDCALENDAR)
            ? output['dates_calendar_system_persiancalendar'] =
                _customDateToString(
                    JulianDateToPersianYazdegardCalendar(jd),
                    CalendarSystem.PERSIANYAZDEGARDCALENDAR)
            : null;

        (_currentCalendarSystem != CalendarSystem.COPTICCALENDAR)
            ? output['dates_calendar_system_copticcalendar'] =
                _customDateToString(
                    JulianDateToCopticCalendar(jd),
                    CalendarSystem.COPTICCALENDAR)
            : null;

        (_currentCalendarSystem != CalendarSystem.POTRZEBIECALENDAR)
            ? output['dates_calendar_system_potrzebiecalendar'] =
                _PotrzebieToString(jd)
            : null;

        output['dates_calendar_system_mayacalendar_daycount'] =
            _invalidMayaDate(jd)
                ? i18n(context, 'dates_calendar_error')
                : JulianDateToMayaDayCount(jd).toString();

        output['dates_calendar_system_mayacalendar_longcount'] =
            _invalidMayaDate(jd)
                ? i18n(context, 'dates_calendar_error')
                : JulianDateToMayaLongCount(jd).join('.');

        output['dates_calendar_system_mayacalendar_haab'] = _invalidMayaDate(jd)
            ? i18n(context, 'dates_calendar_error')
            : MayaLongCountToHaab(JulianDateToMayaLongCount(jd));

        output['dates_calendar_system_mayacalendar_tzolkin'] =
            _invalidMayaDate(jd)
                ? i18n(context, 'dates_calendar_error')
                : MayaLongCountToTzolkin(JulianDateToMayaLongCount(jd));

        (_currentCalendarSystem != CalendarSystem.EXCELTIMESTAMP)
            ? output['dates_calendar_system_exceltimestamp'] =
                _invalidExcelDate(jd)
                    ? i18n(context, 'dates_calendar_excel_error')
                    : (_currentCalendarSystem == CalendarSystem.EXCELTIMESTAMP)
                        ? _currentTimeStamp
                        : JulianDateToExcelTimestamp(jd)
            : null;

        (_currentCalendarSystem != CalendarSystem.UNIXTIMESTAMP)
            ? output['dates_calendar_system_unixtimestamp'] =
                _invalidUnixDate(jd)
                    ? i18n(context, 'dates_calendar_unix_error')
                    : (_currentCalendarSystem == CalendarSystem.UNIXTIMESTAMP)
                        ? _currentTimeStamp
                        : JulianDateToUnixTimestamp(jd)
            : null;
      }

      outputWidget = GCWDefaultOutput(
        child: GCWColumnedMultilineOutput(
            data: output.entries.map((entry) {
              return [i18n(context, entry.key), entry.value];
            }).toList(),
            flexValues: const [1, 1]),
      );
    }
    return outputWidget;
  }

  String _PotrzebieToString(double jd) {
    PotrzebieCalendarOutput? p = JulianDateToPotrzebieCalendar(jd);

    if (p != null) {
      var locale = Localizations.localeOf(context).toString();
      var monthName =
          MONTH_NAMES[CalendarSystem.POTRZEBIECALENDAR]![p.date.month]
              .toString();
      var dateStr =
          replaceMonthNameWithCustomString(p.date, 'yMMMMd', locale, monthName);

      return dateStr.replaceFirst(
          p.date.year.toString(), '${p.date.year} ${p.suffix}');
    } else {
      return '';
    }
  }

  String? _HebrewDateToString(CustomCalendarDate? hebrewDate) {
    if (hebrewDate == null) {
      return i18n(context, 'dates_calendar_error_overflow');
    }
    return _customDateToString(hebrewDate, CalendarSystem.HEBREWCALENDAR);
  }

  String? _customDateToString(CustomCalendarDate? date, CalendarSystem calendar) {
    if (date == null) return null;
    if (date.year < 0) return i18n(context, 'dates_calendar_error');

    var locale = Localizations.localeOf(context).toString();
    return formatCustomDate(date.year,
        monthNames(calendar, date.year)[date.month] ?? '', date.day, locale);
  }

  String? _DateOutputToString(
      BuildContext context, DateTime? date, CalendarSystem calendar) {
    if (date == null) return null;

    var locale = Localizations.localeOf(context).toString();

    switch (calendar) {
      case CalendarSystem.GREGORIANCALENDAR:
      case CalendarSystem.JULIANCALENDAR:
        return DateFormat('yMMMMd', locale).format(date);
      default:
        return null;
    }
  }

  bool _invalidMayaDate(double jd) {
    return (JulianDateToMayaDayCount(jd) < 0);
  }

  bool _invalidExcelDate(double jd) {
    return (jd < JD_EXCEL_START);
  }

  bool _invalidUnixDate(double jd) {
    return (jd < JD_UNIX_START);
  }

  Container _buildUrl(String key) {
    return Container(
        padding: const EdgeInsets.only(top: 15, bottom: 10),
        child: Row(children: <Widget>[
          Expanded(
              flex: 3,
              child: InkWell(
                child: Text(
                  i18n(context, key),
                  style: gcwHyperlinkTextStyle(),
                ),
                onTap: () {
                  launchUrl(Uri.parse(i18n(context, key)));
                },
              ))
        ]));
  }
}
