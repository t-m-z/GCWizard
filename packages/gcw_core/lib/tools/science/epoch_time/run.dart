/// Unix- und Excel-Zeit: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'epoch.dart';
import 'model.dart';

final class EpochTimeTool extends CodecTool<EpochTimeModel> {
  const EpochTimeTool();

  @override
  ToolDefinition get definition => epochTimeDefinition;

  @override
  EpochTimeModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return EpochTimeModel(
      member: values.member,
      date: encode ? values.dateTime('date') : null,
      timestamp: encode ? null : values.decimal('timestamp'),
      zone: values.choice('zone'),
    );
  }

  @override
  Result<ToolOutput> encode(EpochTimeModel model, RunContext ctx) {
    final utc = model.date!.subtract(timeZoneOffset(model.zone));
    final unix = model.member == 'unix_time';
    final text = unix ? unixTimeOf(utc)?.toString() : excelTimeOf(utc);
    return text == null
        ? _error(
            unix ? 'error_epoch_time_unix' : 'error_epoch_time_excel',
            'date',
          )
        : Ok(TextOutput(text));
  }

  @override
  Result<ToolOutput> decode(EpochTimeModel model, RunContext ctx) {
    final timestamp = model.timestamp!;
    final unix = model.member == 'unix_time';
    if (!(timestamp >= 0 && timestamp <= (unix ? maxUnixTime : maxExcelTime))) {
      return _error('error_field_range', 'timestamp');
    }
    if (unix) {
      return timestamp != timestamp.truncateToDouble()
          ? _error('error_field_integer', 'timestamp')
          : Ok(_dates(dateOfUnixTime(timestamp.toInt()), model.zone));
    }
    final (:utc, :leapDay) = dateOfExcelTime(timestamp);
    if (!leapDay) return Ok(_dates(utc, model.zone));
    // Den Tag gibt es in keinem Kalender, also auch nicht in anderen Zonen.
    final time = formatDateTime(utc, separator: ' ').split(' ').last;
    return Ok(
      SectionsOutput([
        (
          labelKey: 'epoch_time.excel_1900',
          output: TextOutput('1900-02-29 $time'),
        ),
      ]),
    );
  }

  /// Datum in UTC und, wenn gewählt, in der Zeitzone.
  static ToolOutput _dates(DateTime utc, String zone) => SectionsOutput([
    for (final (id, date) in [
      ('utc', utc),
      if (zone != 'utc') (zone, utc.add(timeZoneOffset(zone))),
    ])
      (
        labelKey: timeZones.firstWhere((z) => z.id == id).labelKey,
        output: TextOutput(formatDateTime(date, separator: ' ')),
      ),
  ]);

  static Err<ToolOutput> _error(String code, String field) =>
      Err(AppException(code, fields: {'field': field}));
}

ToolEntry createEntry() => const ToolEntry(EpochTimeTool());
