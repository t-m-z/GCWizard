// Unix-Zeit und Excel-Zeit. Die Excel-Werte folgen der Zählung von Microsoft:
// 1 = 01.01.1900, 60 = der erfundene 29.02.1900, 61 = 01.03.1900.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

Future<String> encode(String member, String date, [String zone = 'utc']) async {
  final output = await runOk('epoch_time', {
    'member': member,
    'date': date,
    'zone': zone,
  });
  return (output as TextOutput).value;
}

Future<Map<String, String>> decode(
  String member,
  num timestamp, [
  String zone = 'utc',
]) async {
  final output = await runOk('epoch_time', {
    'member': member,
    'mode': 'decode',
    'timestamp': timestamp,
    'zone': zone,
  });
  return {
    for (final s in (output as SectionsOutput).sections)
      s.labelKey: (s.output as TextOutput).value,
  };
}

void main() {
  const unix = 'unix_time', excel = 'excel_time';

  test('Unix-Zeit in beide Richtungen, mit Zeitzone', () async {
    expect(await decode(unix, 1687033472, 'utc_p0200'), {
      'time_zone.utc': '2023-06-17 20:24:32',
      'time_zone.utc_p0200': '2023-06-17 22:24:32',
    });
    expect(await encode(unix, '2023-06-17T20:24:32'), '1687033472');
    expect(
      await encode(unix, '2023-06-17T22:24:32', 'utc_p0200'),
      '1687033472',
    );
    expect(
      await encode(unix, '2023-06-17T16:54:32', 'utc_m0330'),
      '1687033472',
    );
    expect(await encode(unix, '1970-01-01T00:00:00'), '0');
    expect(await decode(unix, 2147483648), {
      'time_zone.utc': '2038-01-19 03:14:08',
    });
  });

  const excelDays = {
    '1900-01-01T00:00:00': '1',
    '1900-02-28T00:00:00': '59',
    '1900-03-01T00:00:00': '61',
    '2000-01-01T00:00:00': '36526',
    '2008-01-01T00:00:00': '39448',
    '9999-12-31T00:00:00': '2958465',
    '2021-09-05T12:00:00': '44444.5',
  };
  for (final MapEntry(key: date, value: serial) in excelDays.entries) {
    test('Excel $serial', () async {
      expect(await encode(excel, date), serial);
      expect(await decode(excel, num.parse(serial)), {
        'time_zone.utc': date.replaceFirst('T', ' '),
      });
    });
  }

  test('Excel: jede Sekunde eines Tages kommt unverändert zurück', () async {
    for (var i = 0; i < 86400; i += 137) {
      final date = DateTime.utc(2023, 6, 17).add(Duration(seconds: i));
      final serial = await encode(excel, formatDateTime(date));
      expect(await decode(excel, num.parse(serial)), {
        'time_zone.utc': formatDateTime(date, separator: ' '),
      });
    }
  });

  test('Excel: der 29.02.1900 wird als erfundener Tag benannt', () async {
    expect(await decode(excel, 60.25, 'utc_p0100'), {
      'epoch_time.excel_1900': '1900-02-29 06:00:00',
    });
  });

  test('Grenzen werden Fehler', () async {
    Future<String> encodeError(String member, String date, String zone) async =>
        (await runErr('epoch_time', {
          'member': member,
          'date': date,
          'zone': zone,
        })).code;
    Future<String> decodeError(String member, num timestamp) async =>
        (await runErr('epoch_time', {
          'member': member,
          'mode': 'decode',
          'timestamp': timestamp,
        })).code;
    expect(
      await encodeError(unix, '1970-01-01T00:00:00', 'utc_p0100'),
      'error_epoch_time_unix',
    );
    expect(
      await encodeError(excel, '1899-12-31T23:59:59', 'utc'),
      'error_epoch_time_excel',
    );
    expect(
      await encodeError(excel, '1900-02-29T00:00:00', 'utc'),
      'error_field_date',
    );
    expect(await decodeError(unix, 1.5), 'error_field_integer');
    expect(await decodeError(unix, -1), 'error_field_range');
    expect(await decodeError(unix, 864000000001), 'error_field_range');
    expect(await decodeError(excel, 100000001), 'error_field_range');
    expect(await decodeError(excel, double.nan), 'error_field_range');
  });
}
